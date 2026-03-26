import SwiftUI

struct PosterPreviewView: View {
    @Bindable var viewModel: PosterEditorViewModel
    @State private var highResImage: UIImage?
    @State private var isExporting = false
    @State private var showSavedAlert = false
    @State private var appeared = false
    @State private var posterScale: CGFloat = 0.85
    @State private var posterOpacity: CGFloat = 0
    @Environment(\.dismiss) private var dismiss

    private var displayImage: Image? {
        guard let uiImage = highResImage ?? viewModel.previewImage else { return nil }
        return Image(uiImage: uiImage)
    }

    var body: some View {
        ZStack {
            // Background gradient matching palette
            LinearGradient(
                colors: [
                    Color(hex: "0A0A0A"),
                    viewModel.config.palette.background.opacity(0.15),
                    Color(hex: "0A0A0A")
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            // Subtle pattern overlay
            GeometryReader { geo in
                Canvas { context, size in
                    let dotSize: CGFloat = 1
                    let spacing: CGFloat = 24
                    for x in stride(from: 0, through: size.width, by: spacing) {
                        for y in stride(from: 0, through: size.height, by: spacing) {
                            let rect = CGRect(x: x, y: y, width: dotSize, height: dotSize)
                            context.fill(Path(ellipseIn: rect), with: .color(.white.opacity(0.04)))
                        }
                    }
                }
                .frame(width: geo.size.width, height: geo.size.height)
            }
            .ignoresSafeArea()
            .allowsHitTesting(false)

            if let displayImage {
                displayImage
                    .resizable()
                    .scaledToFit()
                    .clipShape(RoundedRectangle(cornerRadius: 4))
                    .shadow(color: .black.opacity(0.4), radius: 30, y: 15)
                    .shadow(color: viewModel.config.palette.accent.opacity(0.1), radius: 40, y: 0)
                    .padding(.horizontal, Padding.extraLarge)
                    .padding(.bottom, 80)
                    .scaleEffect(posterScale)
                    .opacity(posterOpacity)
            } else {
                VStack(spacing: Padding.large) {
                    ProgressView()
                        .tint(.white)
                        .scaleEffect(1.2)
                    Text("Rendu haute résolution...")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.6))
                }
            }
        }
        .overlay(alignment: .bottom) {
            actionButtons
                .offset(y: appeared ? 0 : 60)
                .opacity(appeared ? 1 : 0)
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.hidden, for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .alert("Sauvegardé !", isPresented: $showSavedAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Le poster a ete sauvegarde dans vos photos.")
        }
        .task {
            isExporting = true
            highResImage = await viewModel.generateHighRes()
            isExporting = false

            withAnimation(.spring(response: 0.8, dampingFraction: 0.7)) {
                posterScale = 1.0
                posterOpacity = 1.0
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.3)) {
                appeared = true
            }
        }
    }

    // MARK: - Action Buttons

    private var actionButtons: some View {
        HStack(spacing: Padding.component) {
            // Save button
            Button {
                saveToPhotos()
                triggerHaptic(.medium)
            } label: {
                HStack(spacing: Padding.element) {
                    Image(systemName: "square.and.arrow.down")
                        .font(.body.weight(.semibold))
                    Text("Sauvegarder")
                        .font(.subheadline.weight(.semibold))
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background {
                    RoundedRectangle(cornerRadius: CornerRadius.large)
                        .fill(.white)
                        .shadow(color: .white.opacity(0.15), radius: 16, y: 0)
                }
                .foregroundStyle(.black)
            }

            // Share button
            if let shareImage = displayImage {
                ShareLink(
                    item: shareImage,
                    preview: SharePreview(viewModel.config.title, image: shareImage)
                ) {
                    HStack(spacing: Padding.element) {
                        Image(systemName: "square.and.arrow.up")
                            .font(.body.weight(.semibold))
                        Text("Partager")
                            .font(.subheadline.weight(.semibold))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background {
                        RoundedRectangle(cornerRadius: CornerRadius.large)
                            .fill(.white.opacity(0.12))
                            .overlay {
                                RoundedRectangle(cornerRadius: CornerRadius.large)
                                    .strokeBorder(.white.opacity(0.2), lineWidth: 1)
                            }
                    }
                    .foregroundStyle(.white)
                }
            }
        }
        .padding(.horizontal, Padding.screenHorizontal)
        .padding(.bottom, Padding.section)
        .opacity(isExporting ? 0.5 : 1)
        .disabled(isExporting)
        .animation(.easeInOut(duration: 0.3), value: isExporting)
    }

    // MARK: - Save

    private func saveToPhotos() {
        guard let image = highResImage ?? viewModel.previewImage else { return }
        UIImageWriteToSavedPhotosAlbum(image, nil, nil, nil)
        showSavedAlert = true
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }

    // MARK: - Haptic

    private func triggerHaptic(_ style: UIImpactFeedbackGenerator.FeedbackStyle) {
        UIImpactFeedbackGenerator(style: style).impactOccurred()
    }
}

#if DEBUG
#Preview {
    NavigationStack {
        PosterPreviewView(
            viewModel: PosterEditorViewModel(
                region: .init(
                    center: .init(latitude: 48.8566, longitude: 2.3522),
                    span: .init(latitudeDelta: 0.05, longitudeDelta: 0.05)
                ),
                title: "PARIS",
                subtitle: "FRANCE"
            )
        )
    }
}
#endif
