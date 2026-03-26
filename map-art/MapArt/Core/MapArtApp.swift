import SwiftUI

@main
struct MapArtApp: App {
    @State private var authService = AuthService()
    @State private var hasSeenOnboarding = UserDefaults.standard.bool(forKey: "hasSeenOnboarding")
    @State private var selectedTab = 0
    @State private var refreshTrigger = UUID()

    var body: some Scene {
        WindowGroup {
            Group {
                if !hasSeenOnboarding {
                    OnboardingView {
                        hasSeenOnboarding = true
                    }
                } else if authService.isLoading {
                    ProgressView()
                } else if authService.isAuthenticated {
                    TabView(selection: $selectedTab) {
                        MapWorldView(onMemoryChanged: { refreshTrigger = UUID() })
                            .tabItem { Label("Carte", systemImage: "map") }
                            .tag(0)
                        MemoryCollectionView(refreshTrigger: refreshTrigger)
                            .tabItem { Label("Souvenirs", systemImage: "star") }
                            .tag(1)
                    }
                } else {
                    SignInView()
                }
            }
            .environment(authService)
        }
    }
}
