import MapKit
import UIKit

@Observable @MainActor
final class PosterEditorViewModel {
    var config: PosterConfig
    var previewImage: UIImage?
    var isRendering = false

    private var renderTask: Task<Void, Never>?

    init(region: MKCoordinateRegion, title: String, subtitle: String) {
        self.config = PosterConfig(
            region: region,
            title: title,
            subtitle: subtitle,
            palette: .classic,
            style: .monochrome
        )
    }

    func generatePreview() {
        renderTask?.cancel()
        renderTask = Task {
            isRendering = true
            do {
                let snapshot = try await MapSnapshotService.capture(
                    region: config.region,
                    size: CGSize(width: 750, height: 1000)
                )
                guard !Task.isCancelled else { return }

                let poster = PosterRenderer.render(
                    snapshot: snapshot,
                    config: config,
                    outputSize: CGSize(width: 750, height: 1000)
                )
                guard !Task.isCancelled else { return }
                previewImage = poster
            } catch {
                // Silent fail for MVP
            }
            isRendering = false
        }
    }

    func generateHighRes() async -> UIImage? {
        do {
            let snapshot = try await MapSnapshotService.capture(
                region: config.region,
                size: CGSize(width: 3000, height: 4000)
            )
            return PosterRenderer.render(
                snapshot: snapshot,
                config: config,
                outputSize: CGSize(width: 3000, height: 4000)
            )
        } catch {
            return nil
        }
    }
}
