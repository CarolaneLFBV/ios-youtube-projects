import SwiftUI

struct MemoryCollectionView: View {
    var refreshTrigger: UUID = UUID()
    @State private var viewModel = MemoryCollectionViewModel()

    private let columns = [
        GridItem(.flexible(), spacing: Padding.component),
        GridItem(.flexible(), spacing: Padding.component)
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Padding.large) {
                    searchBar
                    tagChips
                    memoryGrid
                }
                .padding(.horizontal, Padding.screenHorizontal)
                .padding(.top, Padding.element)
            }
            .scrollIndicators(.hidden)
            .navigationTitle("Souvenirs")
            .navigationDestination(for: MemoryItem.self) { memory in
                MemoryDetailView(memory: memory) {
                    Task { await viewModel.load() }
                }
            }
            .overlay {
                if viewModel.filteredMemories.isEmpty && !viewModel.isLoading {
                    ContentUnavailableView(
                        "Aucun souvenir",
                        systemImage: "star",
                        description: Text("Tes souvenirs apparaitront ici.")
                    )
                }
            }
            .task(id: refreshTrigger) {
                await viewModel.load()
            }
        }
    }

    // MARK: - Search Bar

    private var searchBar: some View {
        HStack(spacing: Padding.element) {
            Image(systemName: "magnifyingglass")
                .font(.body)
                .foregroundStyle(.secondary)

            TextField("Rechercher...", text: $viewModel.searchText)
                .textFieldStyle(.plain)
                .autocorrectionDisabled()
        }
        .padding(.horizontal, Padding.large)
        .padding(.vertical, 12)
        .background(Color(UIColor.tertiarySystemFill))
        .clipShape(RoundedRectangle(cornerRadius: CornerRadius.pill))
    }

    // MARK: - Tag Chips

    private var tagChips: some View {
        ScrollView(.horizontal) {
            HStack(spacing: Padding.element) {
                TagChipView(
                    tag: "Tous",
                    isSelected: viewModel.selectedTag == nil,
                    onTap: { viewModel.selectedTag = nil }
                )
                ForEach(viewModel.tags) { tag in
                    TagChipView(
                        tag: tag.tag,
                        isSelected: viewModel.selectedTag == tag.tag,
                        onTap: {
                            viewModel.selectedTag = viewModel.selectedTag == tag.tag ? nil : tag.tag
                        }
                    )
                }
            }
        }
        .scrollIndicators(.hidden)
    }

    // MARK: - Memory Grid

    private var memoryGrid: some View {
        LazyVGrid(columns: columns, spacing: Padding.component) {
            ForEach(viewModel.filteredMemories) { memory in
                NavigationLink(value: memory) {
                    MemoryCardView(memory: memory)
                }
                .buttonStyle(.plain)
            }
        }
    }
}

#if DEBUG
#Preview {
    MemoryCollectionView()
}
#endif
