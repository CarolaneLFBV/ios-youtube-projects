import SwiftUI

struct MemoryDetailView: View {
    @State private var viewModel: MemoryDetailViewModel
    @Environment(\.dismiss) private var dismiss

    init(memory: MemoryItem, onUpdate: @escaping () -> Void) {
        _viewModel = State(initialValue: MemoryDetailViewModel(
            memory: memory, onUpdate: onUpdate
        ))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Padding.extraLarge) {
                posterImage
                photosSection
                titleAndDate
                noteSection
                tagsSection
                Spacer(minLength: Padding.section)
            }
            .padding(.horizontal, Padding.screenHorizontal)
            .padding(.top, Padding.element)
        }
        .scrollIndicators(.hidden)
        .navigationTitle(viewModel.memory.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                HStack(spacing: Padding.large) {
                    Button {
                        viewModel.showEditSheet = true
                    } label: {
                        Image(systemName: "pencil")
                    }

                    Button(role: .destructive) {
                        viewModel.showDeleteConfirmation = true
                    } label: {
                        Image(systemName: "trash")
                            .foregroundStyle(.red)
                    }

                    if let posterPath = viewModel.memory.posterImagePath,
                       let url = APIClient.shared.imageURL(path: posterPath) {
                        ShareLink(item: url) {
                            Image(systemName: "square.and.arrow.up")
                        }
                    }
                }
            }
        }
        .confirmationDialog(
            "Supprimer ce souvenir ?",
            isPresented: $viewModel.showDeleteConfirmation,
            titleVisibility: .visible
        ) {
            Button("Supprimer", role: .destructive) {
                Task {
                    let deleted = await viewModel.deleteMemory()
                    if deleted {
                        viewModel.onUpdate()
                        dismiss()
                    }
                }
            }
            Button("Annuler", role: .cancel) {}
        } message: {
            Text("Cette action est irreversible.")
        }
        .sheet(isPresented: $viewModel.showEditSheet) {
            NavigationStack {
                MemoryEditorView(memory: viewModel.memory) {
                    Task {
                        await viewModel.refresh()
                        viewModel.onUpdate()
                    }
                }
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Fermer") { viewModel.showEditSheet = false }
                    }
                }
            }
        }
    }

    // MARK: - Poster Image

    private var posterImage: some View {
        Group {
            if let posterPath = viewModel.memory.posterImagePath,
               let url = APIClient.shared.imageURL(path: posterPath) {
                AsyncImage(url: url) { image in
                    image
                        .resizable()
                        .scaledToFit()
                } placeholder: {
                    RoundedRectangle(cornerRadius: CornerRadius.large)
                        .fill(viewModel.memory.palette.background)
                        .frame(height: 400)
                        .overlay { ProgressView() }
                }
                .clipShape(RoundedRectangle(cornerRadius: CornerRadius.large))
                .shadow(color: .black.opacity(0.1), radius: 16, y: 8)
            } else {
                RoundedRectangle(cornerRadius: CornerRadius.large)
                    .fill(viewModel.memory.palette.background)
                    .frame(height: 400)
                    .overlay {
                        VStack(spacing: Padding.element) {
                            Text(viewModel.memory.title)
                                .font(.title.weight(.bold))
                                .foregroundStyle(viewModel.memory.palette.text)
                            Text(viewModel.memory.country)
                                .font(.subheadline)
                                .foregroundStyle(viewModel.memory.palette.text.opacity(0.7))
                        }
                    }
            }
        }
    }

    // MARK: - Photos

    @ViewBuilder
    private var photosSection: some View {
        if !viewModel.memory.photos.isEmpty {
            VStack(alignment: .leading, spacing: Padding.element) {
                Text("Photos")
                    .font(.headline)
                PhotoGridView(photos: viewModel.memory.photos)
            }
        }
    }

    // MARK: - Title & Date

    private var titleAndDate: some View {
        VStack(alignment: .leading, spacing: Padding.tight) {
            Text(viewModel.memory.title)
                .font(.title2.weight(.bold))

            Text(viewModel.memory.displayDate)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }

    // MARK: - Note

    @ViewBuilder
    private var noteSection: some View {
        if !viewModel.memory.note.isEmpty {
            Text(viewModel.memory.note)
                .font(.body)
                .foregroundStyle(.secondary)
        }
    }

    // MARK: - Tags

    @ViewBuilder
    private var tagsSection: some View {
        if !viewModel.memory.tags.isEmpty {
            ScrollView(.horizontal) {
                HStack(spacing: Padding.element) {
                    ForEach(viewModel.memory.tags, id: \.self) { tag in
                        TagChipView(tag: tag)
                    }
                }
            }
            .scrollIndicators(.hidden)
        }
    }
}

#if DEBUG
#Preview {
    NavigationStack {
        MemoryDetailView(
            memory: MemoryItem(
                id: UUID().uuidString,
                title: "PARIS",
                note: "Un magnifique voyage",
                date: Date(),
                period: "Été 2024",
                tags: ["voyage", "europe"],
                latitude: 48.8566,
                longitude: 2.3522,
                cityName: "Paris",
                country: "France",
                paletteId: "classic",
                styleId: "monochrome",
                posterImagePath: nil,
                photos: [],
                createdAt: Date(),
                updatedAt: Date()
            ),
            onUpdate: {}
        )
    }
}
#endif
