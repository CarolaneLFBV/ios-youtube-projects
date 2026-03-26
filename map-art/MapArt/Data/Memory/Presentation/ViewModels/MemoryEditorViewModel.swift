import SwiftUI
import MapKit

@Observable @MainActor
final class MemoryEditorViewModel {
    var title = ""
    var note = ""
    var date = Date()
    var period = ""
    var tags: [String] = []
    var newTag = ""
    var selectedPhotos: [UIImage] = []
    var palette: ColorPalette = .classic
    var style: MapStyle = .monochrome
    var isSaving = false
    var showSuccess = false
    var errorMessage: String?
    var existingMemoryId: String?
    var previewImage: UIImage?
    var isGeneratingPreview = false

    let region: MKCoordinateRegion
    let cityName: String
    private var debounceTask: Task<Void, Never>?
    let country: String

    var isEditMode: Bool { existingMemoryId != nil }

    private var previewTask: Task<Void, Never>?

    // Create mode
    init(region: MKCoordinateRegion, cityName: String, country: String) {
        self.region = region
        self.cityName = cityName
        self.country = country
        self.title = cityName
    }

    // Edit mode
    init(memory: MemoryItem) {
        self.existingMemoryId = memory.id
        self.region = MKCoordinateRegion(
            center: memory.coordinate,
            span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
        )
        self.cityName = memory.cityName
        self.country = memory.country
        self.title = memory.title
        self.note = memory.note
        self.date = memory.date
        self.period = memory.period ?? ""
        self.tags = memory.tags
        self.palette = memory.palette
        self.style = MapStyle(rawValue: memory.styleId) ?? .monochrome
    }

    func addTag() {
        let tag = newTag.trimmingCharacters(in: .whitespaces).lowercased()
        guard !tag.isEmpty, !tags.contains(tag) else { return }
        tags.append(tag)
        newTag = ""
    }

    func removeTag(_ tag: String) {
        tags.removeAll { $0 == tag }
    }

    // MARK: - Poster Preview

    func schedulePreviewUpdate() {
        debounceTask?.cancel()
        debounceTask = Task {
            try? await Task.sleep(for: .milliseconds(500))
            guard !Task.isCancelled else { return }
            generatePreview()
        }
    }

    func generatePreview() {
        previewTask?.cancel()
        previewTask = Task {
            isGeneratingPreview = true
            let previewSize = CGSize(width: 750, height: 1000)
            do {
                let snapshot = try await MapSnapshotService.capture(
                    region: region, size: previewSize
                )
                guard !Task.isCancelled else { return }
                let config = PosterConfig(
                    region: region, title: title, subtitle: country,
                    palette: palette, style: style
                )
                let poster = PosterRenderer.render(
                    snapshot: snapshot, config: config,
                    outputSize: previewSize
                )
                guard !Task.isCancelled else { return }
                previewImage = poster
            } catch {
                // Preview generation failed
            }
            isGeneratingPreview = false
        }
    }

    // MARK: - Save

    func save(onComplete: @escaping () -> Void) {
        isSaving = true
        Task {
            do {
                if let memoryId = existingMemoryId {
                    let request = UpdateMemoryRequest(
                        title: title, note: note, date: date,
                        period: period.isEmpty ? nil : period,
                        tags: tags, paletteId: palette.id, styleId: style.rawValue
                    )
                    _ = try await MemoryAPIService.update(id: memoryId, request: request)

                    // Upload nouvelles photos si ajoutées
                    if !selectedPhotos.isEmpty {
                        do {
                            try await MemoryAPIService.uploadPhotos(
                                memoryId: memoryId, images: selectedPhotos
                            )
                        } catch {
                            print("❌ Photo upload error (edit): \(error)")
                        }
                    }
                } else {
                    let exportSize = CGSize(width: 1500, height: 2000)
                    let snapshot = try await MapSnapshotService.capture(
                        region: region, size: exportSize
                    )
                    let config = PosterConfig(
                        region: region, title: title, subtitle: country,
                        palette: palette, style: style
                    )
                    let posterImage = PosterRenderer.render(
                        snapshot: snapshot, config: config,
                        outputSize: CGSize(width: 1500, height: 2000)
                    )
                    let request = CreateMemoryRequest(
                        title: title, note: note, date: date,
                        period: period.isEmpty ? nil : period,
                        tags: tags, latitude: region.center.latitude,
                        longitude: region.center.longitude,
                        cityName: cityName, country: country,
                        paletteId: palette.id, styleId: style.rawValue
                    )
                    let memory = try await MemoryAPIService.create(
                        request: request, posterImage: posterImage
                    )
                    if !selectedPhotos.isEmpty {
                        do {
                            try await MemoryAPIService.uploadPhotos(
                                memoryId: memory.id, images: selectedPhotos
                            )
                        } catch {
                            print("❌ Photo upload error: \(error)")
                        }
                    }
                }
                isSaving = false
                showSuccess = true
            } catch {
                errorMessage = error.localizedDescription
                isSaving = false
            }
        }
    }
}
