import SwiftUI
import PhotosUI
import MapKit
import UIKit

struct MemoryEditorView: View {
    @State private var viewModel: MemoryEditorViewModel
    @State private var showPhotoPicker = false
    @State private var photoPickerItems: [PhotosPickerItem] = []
    @FocusState private var focusedField: Field?
    private let onComplete: () -> Void

    private enum Field { case title, note, period, newTag }

    // Create mode
    init(region: MKCoordinateRegion, cityName: String, country: String, onComplete: @escaping () -> Void) {
        _viewModel = State(initialValue: MemoryEditorViewModel(
            region: region, cityName: cityName, country: country
        ))
        self.onComplete = onComplete
    }

    // Edit mode
    init(memory: MemoryItem, onComplete: @escaping () -> Void) {
        _viewModel = State(initialValue: MemoryEditorViewModel(memory: memory))
        self.onComplete = onComplete
    }

    var body: some View {
        ScrollView {
            VStack(spacing: Padding.section) {
                // MARK: - Poster Preview (top, hero)
                posterPreview

                // MARK: - Style controls (palette + style right under poster)
                paletteSection
                styleSection

                Divider().padding(.horizontal, Padding.large)

                // MARK: - Details
                titleSection
                noteSection
                dateSection
                tagsSection
                photosSection

                Spacer(minLength: 100)
            }
            .padding(.horizontal, Padding.screenHorizontal)
        }
        .scrollIndicators(.hidden)
        .background(Color(UIColor.systemGroupedBackground))
        .overlay(alignment: .bottom) {
            saveButton
        }
        .navigationTitle(viewModel.isEditMode ? "Modifier" : "Nouveau souvenir")
        .navigationBarTitleDisplayMode(.inline)
        .photosPicker(
            isPresented: $showPhotoPicker,
            selection: $photoPickerItems,
            maxSelectionCount: 10,
            matching: .images
        )
        .onChange(of: photoPickerItems) { _, newItems in
            focusedField = nil
            Task { await loadPhotos(from: newItems) }
        }
        .onChange(of: showPhotoPicker) { _, isShowing in
            if !isShowing { focusedField = nil }
        }
        .alert("Erreur", isPresented: .init(
            get: { viewModel.errorMessage != nil },
            set: { if !$0 { viewModel.errorMessage = nil } }
        )) {
            Button("OK") { viewModel.errorMessage = nil }
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
        .successToast(
            isPresented: $viewModel.showSuccess,
            message: viewModel.isEditMode ? "Souvenir modifié" : "Souvenir créé",
            icon: "checkmark.circle.fill"
        ) {
            onComplete()
        }
        .onAppear {
            viewModel.generatePreview()
        }
    }

    // MARK: - Poster Preview

    private var posterPreview: some View {
        ZStack {
            // Colored glow behind poster
            RoundedRectangle(cornerRadius: CornerRadius.large)
                .fill(viewModel.palette.background.opacity(0.3))
                .blur(radius: 30)
                .offset(y: 15)
                .scaleEffect(0.85)

            if let image = viewModel.previewImage {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .clipShape(RoundedRectangle(cornerRadius: CornerRadius.medium))
                    .shadow(color: .black.opacity(0.12), radius: 16, y: 8)
                    .shadow(color: viewModel.palette.background.opacity(0.2), radius: 24, y: 12)
                    .padding(.horizontal, Padding.extraLarge)
                    .contentTransition(.opacity)
            } else {
                RoundedRectangle(cornerRadius: CornerRadius.medium)
                    .fill(Color(UIColor.secondarySystemGroupedBackground))
                    .frame(height: 320)
                    .overlay {
                        VStack(spacing: Padding.component) {
                            ProgressView()
                            Text("Aperçu du poster...")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(.horizontal, Padding.extraLarge)
            }
        }
        .frame(maxHeight: 380)
        .padding(.top, Padding.element)
        .animation(.easeInOut(duration: 0.4), value: viewModel.previewImage != nil)
    }

    // MARK: - Palette Picker

    private var paletteSection: some View {
        VStack(alignment: .leading, spacing: Padding.element) {
            sectionHeader(title: "Palette", icon: "paintpalette")

            ScrollView(.horizontal) {
                HStack(spacing: Padding.component) {
                    ForEach(ColorPalette.all) { palette in
                        paletteButton(palette)
                    }
                }
                .padding(.horizontal, 6)
                .padding(.vertical, 10)
            }
            .scrollIndicators(.hidden)
        }
    }

    private func paletteButton(_ palette: ColorPalette) -> some View {
        let isSelected = viewModel.palette.id == palette.id

        return Button {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.75)) {
                viewModel.palette = palette
            }
            viewModel.generatePreview()
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
        } label: {
            VStack(spacing: Padding.element) {
                ZStack {
                    // Background circle
                    Circle()
                        .fill(palette.background)
                        .frame(width: 54, height: 54)

                    // Roads color ring
                    Circle()
                        .fill(palette.roads)
                        .frame(width: 30, height: 30)

                    // Accent dot
                    Circle()
                        .fill(palette.accent)
                        .frame(width: 14, height: 14)

                    // Water color crescent
                    Circle()
                        .fill(palette.water.opacity(0.6))
                        .frame(width: 10, height: 10)
                        .offset(x: 16, y: -16)
                }
                .overlay {
                    Circle()
                        .strokeBorder(isSelected ? palette.accent : Color.clear, lineWidth: 2.5)
                        .frame(width: 60, height: 60)
                }
                .shadow(color: isSelected ? palette.accent.opacity(0.4) : .black.opacity(0.06), radius: isSelected ? 8 : 4, y: 2)
                .scaleEffect(isSelected ? 1.1 : 1.0)

                Text(palette.name)
                    .font(.caption2.weight(isSelected ? .bold : .regular))
                    .foregroundStyle(isSelected ? .primary : .secondary)
            }
        }
        .buttonStyle(.plain)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isSelected)
    }

    // MARK: - Style Picker

    private var styleSection: some View {
        VStack(alignment: .leading, spacing: Padding.element) {
            sectionHeader(title: "Style", icon: "slider.horizontal.3")

            HStack(spacing: Padding.component) {
                ForEach(MapStyle.allCases) { style in
                    styleButton(style)
                }
            }
        }
    }

    private func styleButton(_ style: MapStyle) -> some View {
        let isSelected = viewModel.style == style

        return Button {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.75)) {
                viewModel.style = style
            }
            viewModel.generatePreview()
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
        } label: {
            VStack(spacing: Padding.element) {
                ZStack {
                    RoundedRectangle(cornerRadius: CornerRadius.medium)
                        .fill(isSelected
                              ? viewModel.palette.accent.opacity(0.12)
                              : Color(UIColor.tertiarySystemFill)
                        )
                    Image(systemName: style.iconName)
                        .font(.title2)
                        .foregroundStyle(isSelected ? viewModel.palette.accent : .secondary)
                        .symbolEffect(.bounce, value: isSelected)
                }
                .frame(height: 52)
                .overlay {
                    RoundedRectangle(cornerRadius: CornerRadius.medium)
                        .strokeBorder(isSelected ? viewModel.palette.accent.opacity(0.4) : .clear, lineWidth: 1.5)
                }

                Text(style.displayName)
                    .font(.caption2.weight(isSelected ? .semibold : .regular))
                    .foregroundStyle(isSelected ? .primary : .secondary)
            }
        }
        .buttonStyle(.plain)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isSelected)
    }

    // MARK: - Title

    private var titleSection: some View {
        VStack(alignment: .leading, spacing: Padding.element) {
            sectionHeader(title: "Titre", icon: "textformat")
            TextField("Titre du souvenir", text: $viewModel.title)
                .font(.body)
                .padding(.horizontal, Padding.large)
                .padding(.vertical, 14)
                .background(Color(UIColor.secondarySystemGroupedBackground))
                .clipShape(RoundedRectangle(cornerRadius: CornerRadius.medium))
                .onSubmit {
                    viewModel.generatePreview()
                }
                .onChange(of: viewModel.title) { _, _ in
                    viewModel.schedulePreviewUpdate()
                }
        }
    }

    // MARK: - Note

    private var noteSection: some View {
        VStack(alignment: .leading, spacing: Padding.element) {
            sectionHeader(title: "Note", icon: "note.text")
            TextEditor(text: $viewModel.note)
                .font(.body)
                .frame(minHeight: 80)
                .scrollContentBackground(.hidden)
                .padding(Padding.component)
                .background(Color(UIColor.secondarySystemGroupedBackground))
                .clipShape(RoundedRectangle(cornerRadius: CornerRadius.medium))
        }
    }

    // MARK: - Date

    private var dateSection: some View {
        VStack(alignment: .leading, spacing: Padding.element) {
            sectionHeader(title: "Date", icon: "calendar")
            HStack(spacing: Padding.component) {
                DatePicker("", selection: $viewModel.date, displayedComponents: .date)
                    .labelsHidden()
                TextField("Période (ex: Été 2024)", text: $viewModel.period)
                    .font(.body)
                    .padding(.horizontal, Padding.large)
                    .padding(.vertical, 14)
                    .background(Color(UIColor.secondarySystemGroupedBackground))
                    .clipShape(RoundedRectangle(cornerRadius: CornerRadius.medium))
            }
        }
    }

    // MARK: - Tags

    private var tagsSection: some View {
        VStack(alignment: .leading, spacing: Padding.element) {
            sectionHeader(title: "Tags", icon: "tag")

            if !viewModel.tags.isEmpty {
                ScrollView(.horizontal) {
                    HStack(spacing: Padding.element) {
                        ForEach(viewModel.tags, id: \.self) { tag in
                            TagChipView(tag: tag, isSelected: true, onTap: {
                                viewModel.removeTag(tag)
                            })
                        }
                    }
                }
                .scrollIndicators(.hidden)
            }

            HStack(spacing: Padding.element) {
                TextField("Nouveau tag", text: $viewModel.newTag)
                    .focused($focusedField, equals: .newTag)
                    .font(.body)
                    .padding(.horizontal, Padding.large)
                    .padding(.vertical, 12)
                    .background(Color(UIColor.secondarySystemGroupedBackground))
                    .clipShape(RoundedRectangle(cornerRadius: CornerRadius.medium))
                    .onSubmit { viewModel.addTag() }

                Button("Ajouter") { viewModel.addTag() }
                    .font(.subheadline.weight(.medium))
                    .disabled(viewModel.newTag.trimmingCharacters(in: .whitespaces).isEmpty)
            }
        }
    }

    // MARK: - Photos

    private var photosSection: some View {
        VStack(alignment: .leading, spacing: Padding.element) {
            sectionHeader(title: "Photos", icon: "photo.on.rectangle")

            photosScrollContent
        }
    }

    private var photosScrollContent: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: Padding.element) {
                Button {
                    showPhotoPicker = true
                } label: {
                    RoundedRectangle(cornerRadius: CornerRadius.medium)
                        .fill(Color(UIColor.tertiarySystemFill))
                        .frame(width: 72, height: 72)
                        .overlay {
                            VStack(spacing: 4) {
                                Image(systemName: "plus.circle.fill")
                                    .font(.title3)
                                Text("Ajouter")
                                    .font(.system(size: 9))
                            }
                            .foregroundStyle(.secondary)
                        }
                }

                ForEach(Array(viewModel.selectedPhotos.enumerated()), id: \.offset) { index, photo in
                    Image(uiImage: photo)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 72, height: 72)
                        .clipShape(RoundedRectangle(cornerRadius: CornerRadius.medium))
                        .overlay(alignment: .topTrailing) {
                            Button {
                                withAnimation { removePhoto(at: index) }
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .font(.caption)
                                    .foregroundStyle(.white)
                                    .background(Circle().fill(.black.opacity(0.5)))
                            }
                            .offset(x: 4, y: -4)
                        }
                }
            }
        }
        .scrollIndicators(.hidden)
    }

    // MARK: - Section Header

    private func sectionHeader(title: String, icon: String) -> some View {
        HStack(spacing: Padding.element) {
            Image(systemName: icon)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Text(title)
                .font(.headline)
        }
    }

    // MARK: - Save Button

    private var saveButton: some View {
        Button {
            viewModel.save { }
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        } label: {
            HStack(spacing: Padding.element) {
                if viewModel.isSaving {
                    ProgressView().tint(.white)
                } else {
                    Image(systemName: viewModel.isEditMode ? "checkmark" : "wand.and.stars")
                        .font(.body.weight(.semibold))
                }
                Text(viewModel.isEditMode ? "Sauvegarder" : "Créer le souvenir")
                    .font(.headline)
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 18)
            .background {
                RoundedRectangle(cornerRadius: CornerRadius.large)
                    .fill(
                        LinearGradient(
                            colors: [Color(hex: "2D2D2D"), Color(hex: "1A1A1A")],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .shadow(color: .black.opacity(0.2), radius: 12, y: 6)
            }
        }
        .disabled(viewModel.isSaving || viewModel.title.isEmpty)
        .opacity(viewModel.title.isEmpty ? 0.5 : 1)
        .padding(.horizontal, Padding.screenHorizontal)
        .padding(.bottom, Padding.section)
        .background {
            Rectangle()
                .fill(.ultraThinMaterial)
                .mask {
                    VStack(spacing: 0) {
                        LinearGradient(colors: [.clear, .black], startPoint: .top, endPoint: .bottom)
                            .frame(height: 20)
                        Color.black
                    }
                }
                .ignoresSafeArea()
        }
    }

    private func removePhoto(at index: Int) {
        viewModel.selectedPhotos.remove(at: index)
    }

    // MARK: - Photo Loading

    private func loadPhotos(from items: [PhotosPickerItem]) async {
        for item in items {
            if let data = try? await item.loadTransferable(type: Data.self),
               let image = UIImage(data: data) {
                viewModel.selectedPhotos.append(image)
            }
        }
        photoPickerItems = []
    }
}

#if DEBUG
#Preview {
    NavigationStack {
        MemoryEditorView(
            region: MKCoordinateRegion(
                center: CLLocationCoordinate2D(latitude: 48.8566, longitude: 2.3522),
                span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
            ),
            cityName: "PARIS",
            country: "FRANCE",
            onComplete: {}
        )
    }
}
#endif
