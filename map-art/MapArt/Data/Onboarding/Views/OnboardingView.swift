import SwiftUI

// MARK: - Data Model

private struct OnboardingPage: Identifiable {
    let id: Int
    let title: String
    let subtitle: String
}

private let onboardingPages: [OnboardingPage] = [
    OnboardingPage(
        id: 0,
        title: "Tes lieux, tes souvenirs",
        subtitle: "Épingle tes endroits préférés sur une carte du monde interactive"
    ),
    OnboardingPage(
        id: 1,
        title: "Transforme-les en œuvres d'art",
        subtitle: "Génère des posters uniques avec des styles et palettes personnalisables"
    ),
    OnboardingPage(
        id: 2,
        title: "Ravive tes plus beaux moments",
        subtitle: "Attache photos, notes et souvenirs a chaque lieu pour ne rien oublier"
    ),
]

// MARK: - Main View

struct OnboardingView: View {
    var onComplete: () -> Void

    @State private var currentPage: Int = 0

    private let pageCount = 3

    var body: some View {
        ZStack {
            Color(hex: "FAFAFA")
                .ignoresSafeArea()

            VStack(spacing: 0) {
                skipButton

                TabView(selection: $currentPage) {
                    ForEach(onboardingPages) { page in
                        OnboardingPageView(page: page, currentPage: currentPage)
                            .tag(page.id)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(.easeInOut(duration: 0.4), value: currentPage)

                bottomControls
            }
        }
    }

    // MARK: - Skip Button

    private var skipButton: some View {
        HStack {
            Spacer()
            if currentPage < pageCount - 1 {
                Button("Passer") {
                    dismiss()
                }
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(Color(hex: "888888"))
                .padding(.trailing, 20)
                .padding(.top, 8)
                .transition(.opacity)
            }
        }
        .frame(height: 44)
        .animation(.easeInOut(duration: 0.3), value: currentPage)
    }

    // MARK: - Bottom Controls

    private var bottomControls: some View {
        VStack(spacing: 20) {
            pageIndicator

            actionButton
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 40)
    }

    // MARK: - Page Indicator

    private var pageIndicator: some View {
        HStack(spacing: 8) {
            ForEach(0..<pageCount, id: \.self) { index in
                Capsule()
                    .fill(index == currentPage ? Color(hex: "2D2D2D") : Color(hex: "D0D0D0"))
                    .frame(
                        width: index == currentPage ? 24 : 6,
                        height: 6
                    )
                    .animation(.spring(response: 0.4, dampingFraction: 0.7), value: currentPage)
            }
        }
    }

    // MARK: - Action Button

    @ViewBuilder
    private var actionButton: some View {
        if currentPage < pageCount - 1 {
            Button {
                withAnimation(.easeInOut(duration: 0.4)) {
                    currentPage += 1
                }
            } label: {
                Text("Suivant")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 54)
                    .background(Color(hex: "2D2D2D"))
                    .clipShape(RoundedRectangle(cornerRadius: 14))
            }
        } else {
            CommencerButton {
                dismiss()
            }
        }
    }

    // MARK: - Dismiss

    private func dismiss() {
        UserDefaults.standard.set(true, forKey: "hasSeenOnboarding")
        onComplete()
    }
}

// MARK: - Commencer Button (with pulse)

private struct CommencerButton: View {
    let action: () -> Void

    @State private var shadowRadius: CGFloat = 4

    var body: some View {
        Button(action: action) {
            Text("Commencer")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 54)
                .background(
                    LinearGradient(
                        colors: [Color(hex: "2D2D2D"), Color(hex: "3A3A3A")],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .shadow(color: Color(hex: "2D2D2D").opacity(0.35), radius: shadowRadius, y: 4)
        }
        .onAppear {
            withAnimation(
                .easeInOut(duration: 1.5)
                .repeatForever(autoreverses: true)
            ) {
                shadowRadius = 12
            }
        }
    }
}

// MARK: - Single Page View

private struct OnboardingPageView: View {
    let page: OnboardingPage
    let currentPage: Int

    private var isActive: Bool { currentPage == page.id }

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            illustrationForPage
                .frame(width: 200, height: 200)
                .scaleEffect(isActive ? 1.0 : 0.8)
                .opacity(isActive ? 1.0 : 0.0)
                .animation(
                    .spring(response: 0.6, dampingFraction: 0.7),
                    value: isActive
                )

            Spacer().frame(height: 40)

            Text(page.title)
                .font(.system(size: 26, weight: .bold))
                .foregroundStyle(Color(hex: "1A1A1A"))
                .tracking(-0.5)
                .multilineTextAlignment(.center)
                .opacity(isActive ? 1.0 : 0.0)
                .offset(y: isActive ? 0 : 10)
                .animation(
                    .spring(response: 0.6, dampingFraction: 0.7).delay(0.1),
                    value: isActive
                )

            Spacer().frame(height: 12)

            Text(page.subtitle)
                .font(.system(size: 15, weight: .regular))
                .foregroundStyle(Color(hex: "888888"))
                .lineSpacing(15 * 0.5)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
                .opacity(isActive ? 1.0 : 0.0)
                .offset(y: isActive ? 0 : 10)
                .animation(
                    .spring(response: 0.6, dampingFraction: 0.7).delay(0.15),
                    value: isActive
                )

            Spacer()
        }
    }

    @ViewBuilder
    private var illustrationForPage: some View {
        switch page.id {
        case 0: MapPinIllustration()
        case 1: PosterIllustration()
        case 2: MemoriesIllustration()
        default: EmptyView()
        }
    }
}

// MARK: - Illustration 1: Map with Pin

private struct MapPinIllustration: View {
    @State private var animate = false

    private let dotColors: [String] = [
        "FF6B6B", "4ECDC4", "FFE66D", "A8E6CF",
        "FF8B94", "7EC8E3", "C9B1FF", "FFB347",
    ]

    var body: some View {
        ZStack {
            // Base map shape
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(hex: "F0EDE8"))
                .frame(width: 140, height: 140)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(Color(hex: "E5E0D8"), lineWidth: 1)
                )
                .overlay(mapLines)

            // Center pin
            pinShape
                .offset(y: -10)

            // Floating dots
            ForEach(0..<dotColors.count, id: \.self) { index in
                floatingDot(index: index)
            }
        }
    }

    private var mapLines: some View {
        ZStack {
            // Horizontal lines
            ForEach(0..<4, id: \.self) { i in
                RoundedRectangle(cornerRadius: 1)
                    .fill(Color(hex: "DDD8D0"))
                    .frame(width: 100, height: 1)
                    .offset(y: CGFloat(i) * 25 - 37)
            }
            // Vertical curve-like lines
            ForEach(0..<3, id: \.self) { i in
                RoundedRectangle(cornerRadius: 1)
                    .fill(Color(hex: "DDD8D0"))
                    .frame(width: 1, height: 90)
                    .offset(x: CGFloat(i) * 35 - 35)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }

    private var pinShape: some View {
        ZStack {
            // Pin shadow
            Ellipse()
                .fill(Color.black.opacity(0.08))
                .frame(width: 16, height: 6)
                .offset(y: 22)

            // Pin body
            VStack(spacing: 0) {
                ZStack {
                    Circle()
                        .fill(Color(hex: "2D2D2D"))
                        .frame(width: 24, height: 24)
                    Circle()
                        .fill(Color.white)
                        .frame(width: 10, height: 10)
                }
                // Pin point
                Triangle()
                    .fill(Color(hex: "2D2D2D"))
                    .frame(width: 12, height: 8)
            }
        }
    }

    private func floatingDot(index: Int) -> some View {
        let angle = Double(index) / Double(dotColors.count) * .pi * 2
        let baseRadius: CGFloat = 85
        let x = cos(angle) * baseRadius
        let y = sin(angle) * baseRadius
        let size: CGFloat = CGFloat.random(in: 6...12)
        let phase = Double(index) * 0.3

        return Circle()
            .fill(Color(hex: dotColors[index]))
            .frame(width: size, height: size)
            .offset(
                x: x + (animate ? CGFloat(sin(phase + 1.0) * 6) : 0),
                y: y + (animate ? CGFloat(cos(phase + 0.5) * 6) : 0)
            )
            .opacity(0.85)
            .onAppear {
                withAnimation(
                    .easeInOut(duration: Double.random(in: 2.0...3.0))
                    .repeatForever(autoreverses: true)
                    .delay(phase * 0.2)
                ) {
                    animate = true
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

// MARK: - Illustration 2: Poster with Palettes

private struct PosterIllustration: View {
    @State private var animate = false
    @State private var sparkleVisible = false

    private let paletteColors: [String] = [
        "FF6B6B", "4ECDC4", "FFE66D", "A8E6CF",
        "C9B1FF", "FFB347",
    ]

    var body: some View {
        ZStack {
            // Poster card
            posterCard

            // Floating palette circles (orbiting)
            ForEach(0..<paletteColors.count, id: \.self) { index in
                orbitingDot(index: index)
            }

            // Sparkle effect
            sparkleEffect
        }
    }

    private var posterCard: some View {
        VStack(spacing: 0) {
            // Map area
            RoundedRectangle(cornerRadius: 4)
                .fill(Color(hex: "F5F0E8"))
                .frame(width: 100, height: 120)
                .overlay(
                    // Map lines inside poster
                    VStack(spacing: 8) {
                        ForEach(0..<5, id: \.self) { i in
                            HStack(spacing: 6) {
                                ForEach(0..<3, id: \.self) { j in
                                    RoundedRectangle(cornerRadius: 1)
                                        .fill(Color(hex: "E0DAD0"))
                                        .frame(height: 1)
                                }
                            }
                            .padding(.horizontal, 12)
                            .offset(x: CGFloat(i % 2 == 0 ? 4 : -4))
                        }
                    }
                )

            // Title bar
            RoundedRectangle(cornerRadius: 0)
                .fill(Color(hex: "2D2D2D"))
                .frame(width: 100, height: 28)
                .overlay(
                    VStack(spacing: 2) {
                        RoundedRectangle(cornerRadius: 1)
                            .fill(Color.white.opacity(0.7))
                            .frame(width: 50, height: 3)
                        RoundedRectangle(cornerRadius: 1)
                            .fill(Color.white.opacity(0.4))
                            .frame(width: 30, height: 2)
                    }
                )
        }
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .shadow(color: .black.opacity(0.08), radius: 12, y: 4)
    }

    private func orbitingDot(index: Int) -> some View {
        let baseAngle = Double(index) / Double(paletteColors.count) * .pi * 2
        let radius: CGFloat = 90
        let animatedAngle = animate ? baseAngle + 0.3 : baseAngle
        let x = cos(animatedAngle) * radius
        let y = sin(animatedAngle) * radius
        let size: CGFloat = CGFloat.random(in: 8...14)

        return Circle()
            .fill(Color(hex: paletteColors[index]))
            .frame(width: size, height: size)
            .offset(x: x, y: y)
            .opacity(0.8)
            .onAppear {
                withAnimation(
                    .easeInOut(duration: 3.0)
                    .repeatForever(autoreverses: true)
                ) {
                    animate = true
                }
            }
    }

    private var sparkleEffect: some View {
        ZStack {
            // Star sparkle near top-right of poster
            Image(systemName: "sparkle")
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(Color(hex: "FFD700"))
                .offset(x: 58, y: -70)
                .opacity(sparkleVisible ? 1.0 : 0.3)
                .scaleEffect(sparkleVisible ? 1.2 : 0.8)

            Image(systemName: "sparkle")
                .font(.system(size: 10, weight: .bold))
                .foregroundStyle(Color(hex: "FFD700").opacity(0.7))
                .offset(x: 68, y: -55)
                .opacity(sparkleVisible ? 0.8 : 0.2)
                .scaleEffect(sparkleVisible ? 1.0 : 0.6)
        }
        .onAppear {
            withAnimation(
                .easeInOut(duration: 1.8)
                .repeatForever(autoreverses: true)
            ) {
                sparkleVisible = true
            }
        }
    }
}

// MARK: - Illustration 3: Memories Stack

private struct MemoriesIllustration: View {
    @State private var appeared = false

    var body: some View {
        ZStack {
            // Photo stack - back photo
            photoRect
                .rotationEffect(.degrees(-8))
                .offset(x: -8, y: 4)
                .opacity(appeared ? 1.0 : 0.0)
                .scaleEffect(appeared ? 1.0 : 0.8)
                .animation(
                    .spring(response: 0.6, dampingFraction: 0.7).delay(0.0),
                    value: appeared
                )

            // Photo stack - front photo
            photoRect
                .rotationEffect(.degrees(4))
                .offset(x: 6, y: -4)
                .opacity(appeared ? 1.0 : 0.0)
                .scaleEffect(appeared ? 1.0 : 0.8)
                .animation(
                    .spring(response: 0.6, dampingFraction: 0.7).delay(0.15),
                    value: appeared
                )

            // Note icon
            noteIcon
                .offset(x: -55, y: 50)
                .opacity(appeared ? 1.0 : 0.0)
                .scaleEffect(appeared ? 1.0 : 0.8)
                .animation(
                    .spring(response: 0.6, dampingFraction: 0.7).delay(0.3),
                    value: appeared
                )

            // Tag chip
            tagChip
                .offset(x: 55, y: 55)
                .opacity(appeared ? 1.0 : 0.0)
                .scaleEffect(appeared ? 1.0 : 0.8)
                .animation(
                    .spring(response: 0.6, dampingFraction: 0.7).delay(0.45),
                    value: appeared
                )

            // Heart
            heartIcon
                .offset(x: 55, y: -55)
                .opacity(appeared ? 1.0 : 0.0)
                .scaleEffect(appeared ? 1.0 : 0.8)
                .animation(
                    .spring(response: 0.6, dampingFraction: 0.7).delay(0.6),
                    value: appeared
                )
        }
        .onAppear {
            appeared = true
        }
    }

    private var photoRect: some View {
        RoundedRectangle(cornerRadius: 10)
            .fill(Color.white)
            .frame(width: 90, height: 110)
            .shadow(color: .black.opacity(0.06), radius: 8, y: 3)
            .overlay(
                VStack(spacing: 0) {
                    // Image placeholder area
                    RoundedRectangle(cornerRadius: 6)
                        .fill(
                            LinearGradient(
                                colors: [Color(hex: "E8E4DE"), Color(hex: "D8D4CE")],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 74, height: 70)
                        .overlay(
                            // Mountain/landscape hint
                            ZStack {
                                // Sun
                                Circle()
                                    .fill(Color(hex: "FFE66D").opacity(0.6))
                                    .frame(width: 14, height: 14)
                                    .offset(x: 18, y: -16)

                                // Mountain shapes
                                Triangle()
                                    .fill(Color(hex: "C5BFB5"))
                                    .frame(width: 40, height: 25)
                                    .offset(x: -8, y: 14)

                                Triangle()
                                    .fill(Color(hex: "B5AFA5"))
                                    .frame(width: 30, height: 20)
                                    .offset(x: 14, y: 16)
                            }
                        )
                        .padding(.top, 8)

                    Spacer()

                    // Caption lines
                    VStack(spacing: 3) {
                        RoundedRectangle(cornerRadius: 1)
                            .fill(Color(hex: "D0D0D0"))
                            .frame(width: 50, height: 3)
                        RoundedRectangle(cornerRadius: 1)
                            .fill(Color(hex: "E0E0E0"))
                            .frame(width: 30, height: 2)
                    }
                    .padding(.bottom, 10)
                }
            )
    }

    private var noteIcon: some View {
        RoundedRectangle(cornerRadius: 6)
            .fill(Color(hex: "FFE66D"))
            .frame(width: 36, height: 36)
            .overlay(
                VStack(spacing: 3) {
                    ForEach(0..<3, id: \.self) { _ in
                        RoundedRectangle(cornerRadius: 1)
                            .fill(Color(hex: "E6CF5A"))
                            .frame(width: 20, height: 2)
                    }
                }
            )
            .shadow(color: Color(hex: "FFE66D").opacity(0.3), radius: 6, y: 2)
    }

    private var tagChip: some View {
        HStack(spacing: 3) {
            Circle()
                .fill(Color(hex: "4ECDC4"))
                .frame(width: 6, height: 6)
            RoundedRectangle(cornerRadius: 1)
                .fill(Color(hex: "2D2D2D").opacity(0.5))
                .frame(width: 18, height: 3)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .background(
            Capsule()
                .fill(Color.white)
                .shadow(color: .black.opacity(0.06), radius: 4, y: 2)
        )
    }

    private var heartIcon: some View {
        ZStack {
            Circle()
                .fill(Color(hex: "FF6B6B").opacity(0.15))
                .frame(width: 36, height: 36)

            HeartShape()
                .fill(Color(hex: "FF6B6B"))
                .frame(width: 18, height: 16)
        }
    }
}

// MARK: - Heart Shape

private struct HeartShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let width = rect.width
        let height = rect.height

        path.move(to: CGPoint(x: width * 0.5, y: height))
        path.addCurve(
            to: CGPoint(x: 0, y: height * 0.25),
            control1: CGPoint(x: width * 0.1, y: height * 0.75),
            control2: CGPoint(x: 0, y: height * 0.5)
        )
        path.addArc(
            center: CGPoint(x: width * 0.25, y: height * 0.25),
            radius: width * 0.25,
            startAngle: .degrees(180),
            endAngle: .degrees(0),
            clockwise: false
        )
        path.addArc(
            center: CGPoint(x: width * 0.75, y: height * 0.25),
            radius: width * 0.25,
            startAngle: .degrees(180),
            endAngle: .degrees(0),
            clockwise: false
        )
        path.addCurve(
            to: CGPoint(x: width * 0.5, y: height),
            control1: CGPoint(x: width, y: height * 0.5),
            control2: CGPoint(x: width * 0.9, y: height * 0.75)
        )

        return path
    }
}

// Color(hex:) extension already defined in ColorPalette.swift

// MARK: - Preview

#Preview {
    OnboardingView {
        print("Onboarding complete")
    }
}
