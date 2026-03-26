import SwiftUI
import MapKit

struct MapWorldView: View {
    var onMemoryChanged: (() -> Void)?
    @State private var viewModel = MapWorldViewModel()

    var body: some View {
        NavigationStack {
            ZStack {
                if viewModel.memories.isEmpty && !viewModel.isLoading {
                    emptyState
                } else {
                    mapContent
                }

                // FAB button
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        fabButton
                            .padding(.trailing, Padding.screenHorizontal)
                            .padding(.bottom, Padding.section)
                    }
                }
            }
            .navigationTitle("Carte")
            .navigationBarTitleDisplayMode(.inline)
            .navigationDestination(item: $viewModel.selectedMemory) { memory in
                MemoryDetailView(memory: memory) {
                    Task { await viewModel.loadMemories() }
                    onMemoryChanged?()
                }
            }
            .fullScreenCover(isPresented: $viewModel.showCreateFlow) {
                CreateMemoryFlow {
                    Task { await viewModel.loadMemories() }
                    onMemoryChanged?()
                }
            }
            .task { await viewModel.loadMemories() }
        }
    }

    // MARK: - Map Content

    private var mapContent: some View {
        Map(position: $viewModel.cameraPosition) {
            ForEach(viewModel.memories) { memory in
                Annotation(memory.title, coordinate: memory.coordinate) {
                    Button {
                        viewModel.selectedMemory = memory
                    } label: {
                        pinView(for: memory)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .mapStyle(.standard(pointsOfInterest: .excludingAll))
        .mapControls {
            MapCompass()
            MapScaleView()
        }
    }

    private func pinView(for memory: MemoryItem) -> some View {
        VStack(spacing: 0) {
            // Poster card
            VStack(spacing: 0) {
                // Thumbnail du vrai poster
                if let thumbPath = memory.thumbnailPath,
                   let url = APIClient.shared.imageURL(path: thumbPath) {
                    AsyncImage(url: url) { image in
                        image
                            .resizable()
                            .scaledToFill()
                    } placeholder: {
                        Rectangle()
                            .fill(memory.palette.background)
                            .overlay {
                                // Fallback mini roads pendant le chargement
                                VStack(spacing: 4) {
                                    memory.palette.roads.frame(height: 0.5)
                                    HStack {
                                        memory.palette.roads.frame(width: 0.5)
                                        Spacer()
                                        memory.palette.roads.frame(width: 0.5)
                                    }
                                }
                                .padding(6)
                            }
                    }
                    .frame(width: 56, height: 72)
                    .clipped()
                } else {
                    Rectangle()
                        .fill(memory.palette.background)
                        .frame(width: 56, height: 72)
                        .overlay {
                            VStack(spacing: 4) {
                                memory.palette.roads.frame(height: 0.5)
                                HStack {
                                    memory.palette.roads.frame(width: 0.5)
                                    Spacer()
                                    memory.palette.roads.frame(width: 0.5)
                                }
                            }
                            .padding(6)
                        }
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 6))
            .overlay {
                RoundedRectangle(cornerRadius: 6)
                    .strokeBorder(.white, lineWidth: 2)
            }
            .shadow(color: .black.opacity(0.25), radius: 8, y: 4)

            // Triangle pointer
            Triangle()
                .fill(.white)
                .frame(width: 14, height: 8)
                .offset(y: -1)

            // City name
            Text(memory.title)
                .font(.system(size: 10, weight: .bold))
                .foregroundStyle(.primary)
                .padding(.horizontal, 6)
                .padding(.vertical, 2)
                .background(.ultraThinMaterial)
                .clipShape(Capsule())
                .padding(.top, 2)
        }
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: Padding.large) {
            Image(systemName: "map")
                .font(.system(size: 48))
                .foregroundStyle(.secondary)

            Text("Crée ton premier souvenir")
                .font(.title3.weight(.semibold))

            Text("Choisis un lieu sur la carte et crée un poster unique.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, Padding.extraLarge)

            Button {
                viewModel.showCreateFlow = true
            } label: {
                HStack(spacing: Padding.element) {
                    Image(systemName: "plus")
                        .font(.body.weight(.semibold))
                    Text("Créer un souvenir")
                        .font(.headline)
                }
                .foregroundStyle(.white)
                .padding(.horizontal, Padding.extraLarge)
                .padding(.vertical, 14)
                .background {
                    RoundedRectangle(cornerRadius: CornerRadius.large)
                        .fill(
                            LinearGradient(
                                colors: [Color(hex: "2D2D2D"), Color(hex: "1A1A1A")],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                }
            }
        }
    }

    // MARK: - FAB

    private var fabButton: some View {
        Button {
            viewModel.showCreateFlow = true
        } label: {
            Image(systemName: "plus")
                .font(.title2.weight(.semibold))
                .foregroundStyle(.white)
                .frame(width: 56, height: 56)
                .background {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [Color(hex: "2D2D2D"), Color(hex: "1A1A1A")],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .shadow(color: .black.opacity(0.25), radius: 12, y: 6)
                }
        }
    }
}

// MARK: - Triangle Shape

private struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.closeSubpath()
        return path
    }
}

#if DEBUG
#Preview {
    MapWorldView()
}
#endif
