import SwiftUI
import MapKit

struct PosterEditorView: View {
    @State private var viewModel: PosterEditorViewModel
    @State private var showExport = false
    @State private var appeared = false
    @State private var posterRotation: Double = 0

    init(region: MKCoordinateRegion, title: String, subtitle: String) {
        _viewModel = State(initialValue: PosterEditorViewModel(
            region: region,
            title: title,
            subtitle: subtitle
        ))
    }

    var body: some View {
        ScrollView {
            VStack(spacing: Padding.extraLarge) {
                posterPreview
                    .padding(.top, Padding.element)

                titleEditor

                palettePicker

                stylePicker

                Spacer(minLength: 100)
            }
            .padding(.horizontal, Padding.screenHorizontal)
        }
        .scrollIndicators(.hidden)
        .background {
            LinearGradient(
                colors: [
                    Color(UIColor.systemGroupedBackground),
                    Color(UIColor.systemGroupedBackground).opacity(0.95),
                    viewModel.config.palette.background.opacity(0.08)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            .animation(.easeInOut(duration: 0.6), value: viewModel.config.palette.id)
        }
        .overlay(alignment: .bottom) {
            exportButton
        }
        .navigationTitle("Personnaliser")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            viewModel.generatePreview()
            withAnimation(.spring(response: 0.7, dampingFraction: 0.75).delay(0.1)) {
                appeared = true
            }
        }
        .navigationDestination(isPresented: $showExport) {
            PosterPreviewView(viewModel: viewModel)
        }
    }

    // MARK: - Preview

    private var posterPreview: some View {
        ZStack {
            RoundedRectangle(cornerRadius: CornerRadius.large)
                .fill(viewModel.config.palette.background.opacity(0.3))
                .blur(radius: 30)
                .offset(y: 20)
                .scaleEffect(0.85)

            if let image = viewModel.previewImage {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .clipShape(RoundedRectangle(cornerRadius: CornerRadius.medium))
                    .shadow(color: .black.opacity(0.12), radius: 20, y: 10)
                    .shadow(color: viewModel.config.palette.background.opacity(0.2), radius: 30, y: 15)
                    .rotation3DEffect(
                        .degrees(posterRotation),
                        axis: (x: 0, y: 1, z: 0),
                        perspective: 0.5
                    )
                    .padding(.horizontal, Padding.large)
                    .contentTransition(.opacity)
                    .transition(.scale(scale: 0.9).combined(with: .opacity))
            } else {
                RoundedRectangle(cornerRadius: CornerRadius.medium)
                    .fill(Color(UIColor.secondarySystemGroupedBackground))
                    .overlay {
                        VStack(spacing: Padding.component) {
                            ProgressView()
                            Text("Génération...")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .frame(height: 420)
                    .padding(.horizontal, Padding.large)
            }
        }
        .frame(maxHeight: 460)
        .offset(y: appeared ? 0 : 30)
        .opacity(appeared ? 1 : 0)
    }

    // MARK: - Title Editor

    private var titleEditor: some View {
        VStack(alignment: .leading, spacing: Padding.component) {
            sectionHeader(title: "Texte", icon: "textformat")

            VStack(spacing: Padding.component) {
                customTextField(placeholder: "Titre", text: $viewModel.config.title)
                    .onChange(of: viewModel.config.title) { _, _ in
                        viewModel.generatePreview()
                    }

                customTextField(placeholder: "Sous-titre", text: $viewModel.config.subtitle)
                    .onChange(of: viewModel.config.subtitle) { _, _ in
                        viewModel.generatePreview()
                    }
            }
        }
        .offset(y: appeared ? 0 : 20)
        .opacity(appeared ? 1 : 0)
    }

    private func customTextField(placeholder: String, text: Binding<String>) -> some View {
        TextField(placeholder, text: text)
            .font(.body)
            .padding(.horizontal, Padding.large)
            .padding(.vertical, 14)
            .background(Color(UIColor.secondarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: CornerRadius.medium))
    }

    // MARK: - Palette Picker

    private var palettePicker: some View {
        VStack(alignment: .leading, spacing: Padding.component) {
            sectionHeader(title: "Palette", icon: "paintpalette")

            ScrollView(.horizontal) {
                HStack(spacing: Padding.component) {
                    ForEach(ColorPalette.all) { palette in
                        paletteButton(palette)
                    }
                }
                .padding(.horizontal, 2)
                .padding(.vertical, 4)
            }
            .scrollIndicators(.hidden)
        }
        .offset(y: appeared ? 0 : 20)
        .opacity(appeared ? 1 : 0)
    }

    private func paletteButton(_ palette: ColorPalette) -> some View {
        let isSelected = viewModel.config.palette.id == palette.id

        return Button {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.75)) {
                viewModel.config.palette = palette
            }
            viewModel.generatePreview()
            triggerHaptic(.light)
        } label: {
            VStack(spacing: Padding.element) {
                RoundedRectangle(cornerRadius: 8)
                    .fill(palette.background)
                    .frame(width: 56, height: 72)
                    .overlay {
                        VStack(spacing: 2) {
                            RoundedRectangle(cornerRadius: 3)
                                .fill(palette.water.opacity(0.4))
                                .frame(height: 36)
                                .overlay {
                                    VStack(spacing: 6) {
                                        palette.roads
                                            .frame(height: 1)
                                        HStack(spacing: 0) {
                                            palette.roads
                                                .frame(width: 1)
                                            Spacer()
                                            palette.roads
                                                .frame(width: 1)
                                        }
                                    }
                                    .padding(4)
                                }

                            VStack(spacing: 1) {
                                RoundedRectangle(cornerRadius: 1)
                                    .fill(palette.text)
                                    .frame(width: 28, height: 3)
                                RoundedRectangle(cornerRadius: 1)
                                    .fill(palette.text.opacity(0.5))
                                    .frame(width: 18, height: 2)
                            }
                            .padding(.bottom, 4)
                        }
                        .padding(4)
                    }
                    .overlay {
                        RoundedRectangle(cornerRadius: 8)
                            .strokeBorder(isSelected ? palette.accent : .clear, lineWidth: 2)
                    }
                    .shadow(color: isSelected ? palette.accent.opacity(0.3) : .clear, radius: 8, y: 2)
                    .scaleEffect(isSelected ? 1.05 : 1.0)

                Text(palette.name)
                    .font(.caption2.weight(isSelected ? .semibold : .regular))
                    .foregroundStyle(isSelected ? .primary : .secondary)
            }
        }
        .buttonStyle(.plain)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isSelected)
    }

    // MARK: - Style Picker

    private var stylePicker: some View {
        VStack(alignment: .leading, spacing: Padding.component) {
            sectionHeader(title: "Style", icon: "slider.horizontal.3")

            HStack(spacing: Padding.component) {
                ForEach(MapStyle.allCases) { style in
                    styleButton(style)
                }
            }
        }
        .offset(y: appeared ? 0 : 20)
        .opacity(appeared ? 1 : 0)
    }

    private func styleButton(_ style: MapStyle) -> some View {
        let isSelected = viewModel.config.style == style

        return Button {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.75)) {
                viewModel.config.style = style
            }
            viewModel.generatePreview()
            triggerHaptic(.light)
        } label: {
            VStack(spacing: Padding.element) {
                ZStack {
                    RoundedRectangle(cornerRadius: CornerRadius.medium)
                        .fill(isSelected
                              ? viewModel.config.palette.accent.opacity(0.12)
                              : Color(UIColor.tertiarySystemFill)
                        )

                    Image(systemName: style.iconName)
                        .font(.title2)
                        .foregroundStyle(isSelected ? viewModel.config.palette.accent : .secondary)
                        .symbolEffect(.bounce, value: isSelected)
                }
                .frame(height: 56)
                .overlay {
                    RoundedRectangle(cornerRadius: CornerRadius.medium)
                        .strokeBorder(isSelected ? viewModel.config.palette.accent.opacity(0.4) : .clear, lineWidth: 1.5)
                }

                Text(style.displayName)
                    .font(.caption2.weight(isSelected ? .semibold : .regular))
                    .foregroundStyle(isSelected ? .primary : .secondary)
            }
        }
        .buttonStyle(.plain)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isSelected)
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

    // MARK: - Export Button

    private var exportButton: some View {
        Button {
            showExport = true
            triggerHaptic(.medium)
        } label: {
            HStack(spacing: Padding.element) {
                Image(systemName: "square.and.arrow.up")
                    .font(.body.weight(.semibold))
                Text("Exporter")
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

    // MARK: - Haptic

    private func triggerHaptic(_ style: UIImpactFeedbackGenerator.FeedbackStyle) {
        UIImpactFeedbackGenerator(style: style).impactOccurred()
    }
}

#if DEBUG
#Preview {
    NavigationStack {
        PosterEditorView(
            region: MKCoordinateRegion(
                center: CLLocationCoordinate2D(latitude: 48.8566, longitude: 2.3522),
                span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
            ),
            title: "PARIS",
            subtitle: "FRANCE"
        )
    }
}
#endif
