import SwiftUI
import MapKit

struct MapPickerView: View {
    var onSelect: ((MKCoordinateRegion, String, String) -> Void)?

    @State private var viewModel = MapPickerViewModel()
    @State private var appeared = false
    @State private var crosshairPulse = false
    @FocusState private var isSearchFocused: Bool

    var body: some View {
        NavigationStack {
            ZStack(alignment: .top) {
                Map(position: $viewModel.cameraPosition) {}
                    .mapStyle(.standard(pointsOfInterest: .excludingAll))
                    .mapControls {
                        MapCompass()
                        MapScaleView()
                    }
                    .onMapCameraChange(frequency: .continuous) { context in
                        viewModel.selectedRegion = context.region
                    }
                    .onTapGesture {
                        isSearchFocused = false
                    }
                    .ignoresSafeArea()

                VStack(spacing: 0) {
                    searchBar
                    if !viewModel.searchResults.isEmpty {
                        searchResultsList
                            .transition(.move(edge: .top).combined(with: .opacity))
                    }
                }
                .padding(.horizontal, Padding.screenHorizontal)
                .padding(.top, Padding.element)
                .animation(.spring(response: 0.35, dampingFraction: 0.85), value: viewModel.searchResults.isEmpty)
            }
            .overlay(alignment: .center) {
                crosshairIndicator
                    .allowsHitTesting(false)
            }
            .overlay(alignment: .bottom) {
                bottomGradientAndButton
            }
            .navigationBarHidden(true)
        }
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.2)) {
                appeared = true
            }
            withAnimation(.easeInOut(duration: 2.0).repeatForever(autoreverses: true)) {
                crosshairPulse = true
            }
        }
    }

    // MARK: - Crosshair Indicator

    private var crosshairIndicator: some View {
        ZStack {
            // Outer pulsing ring
            Circle()
                .stroke(Color.primary.opacity(0.15), lineWidth: 1.5)
                .frame(width: 56, height: 56)
                .scaleEffect(crosshairPulse ? 1.15 : 0.95)

            // Inner ring
            Circle()
                .stroke(Color.primary.opacity(0.4), lineWidth: 2)
                .frame(width: 28, height: 28)

            // Center dot
            Circle()
                .fill(Color.primary.opacity(0.6))
                .frame(width: 6, height: 6)

            // Crosshair lines
            ForEach(0..<4, id: \.self) { index in
                RoundedRectangle(cornerRadius: 1)
                    .fill(Color.primary.opacity(0.35))
                    .frame(width: 1.5, height: 10)
                    .offset(y: -22)
                    .rotationEffect(.degrees(Double(index) * 90))
            }
        }
        .shadow(color: .white.opacity(0.5), radius: 8)
    }

    // MARK: - Search Bar

    private var searchBar: some View {
        HStack(spacing: Padding.element) {
            Image(systemName: "magnifyingglass")
                .font(.body.weight(.medium))
                .foregroundStyle(.secondary)

            TextField("Rechercher un lieu...", text: $viewModel.searchText)
                .textFieldStyle(.plain)
                .autocorrectionDisabled()
                .focused($isSearchFocused)
                .onChange(of: viewModel.searchText) { _, newValue in
                    viewModel.updateSearch(newValue)
                }

            if !viewModel.searchText.isEmpty {
                Button {
                    withAnimation(.spring(response: 0.3)) {
                        viewModel.searchText = ""
                        viewModel.searchResults = []
                    }
                    triggerHaptic(.light)
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.body)
                        .foregroundStyle(.tertiary)
                }
                .transition(.scale.combined(with: .opacity))
            }
        }
        .padding(.horizontal, Padding.large)
        .padding(.vertical, 14)
        .background {
            RoundedRectangle(cornerRadius: CornerRadius.pill)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.08), radius: 12, y: 4)
        }
        .offset(y: appeared ? 0 : -60)
        .opacity(appeared ? 1 : 0)
    }

    // MARK: - Search Results

    private var searchResultsList: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 0) {
                ForEach(Array(viewModel.searchResults.prefix(5).enumerated()), id: \.element) { index, result in
                    Button {
                        isSearchFocused = false
                        Task { await viewModel.selectResult(result) }
                        triggerHaptic(.medium)
                    } label: {
                        HStack(spacing: Padding.component) {
                            Image(systemName: "mappin.circle.fill")
                                .font(.title3)
                                .foregroundStyle(.secondary)
                                .frame(width: 32)

                            VStack(alignment: .leading, spacing: 2) {
                                Text(result.title)
                                    .font(.subheadline.weight(.medium))
                                    .foregroundStyle(.primary)
                                Text(result.subtitle)
                                    .font(.caption)
                                    .foregroundStyle(.tertiary)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)

                            Image(systemName: "arrow.up.left")
                                .font(.caption)
                                .foregroundStyle(.tertiary)
                        }
                        .padding(.vertical, Padding.component)
                        .padding(.horizontal, Padding.large)
                    }

                    if index < min(4, viewModel.searchResults.count - 1) {
                        Divider()
                            .padding(.leading, 56)
                    }
                }
            }
        }
        .frame(maxHeight: 280)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: CornerRadius.large))
        .shadow(color: .black.opacity(0.08), radius: 16, y: 8)
        .padding(.top, Padding.element)
    }

    // MARK: - Bottom Gradient & Button

    private var bottomGradientAndButton: some View {
        VStack(spacing: 0) {
            // Gradient fade
            LinearGradient(
                colors: [.clear, .black.opacity(0.02), .black.opacity(0.08)],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(height: 80)
            .allowsHitTesting(false)

            createButton
                .padding(.horizontal, Padding.screenHorizontal)
                .padding(.bottom, Padding.section)
                .background(.ultraThinMaterial.opacity(0.6))
        }
    }

    private var buttonLabel: some View {
        HStack(spacing: Padding.element) {
            Image(systemName: "wand.and.stars")
                .font(.body.weight(.semibold))
            Text(onSelect != nil ? "Suivant" : "Créer le poster")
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
                .shadow(color: .black.opacity(0.25), radius: 16, y: 8)
        }
    }

    @ViewBuilder
    private var createButton: some View {
        if let onSelect {
            Button {
                onSelect(viewModel.selectedRegion, viewModel.selectedTitle, viewModel.selectedSubtitle)
            } label: {
                buttonLabel
            }
        } else {
            NavigationLink {
                PosterEditorView(
                    region: viewModel.selectedRegion,
                    title: viewModel.selectedTitle,
                    subtitle: viewModel.selectedSubtitle
                )
            } label: {
                buttonLabel
            }
        }
    }

    // MARK: - Haptic

    private func triggerHaptic(_ style: UIImpactFeedbackGenerator.FeedbackStyle) {
        UIImpactFeedbackGenerator(style: style).impactOccurred()
    }
}

#if DEBUG
#Preview {
    MapPickerView()
}
#endif
