import SwiftUI
import SwiftData

/// Point d'entrée principal de l'application NutriScan
@main
struct NutriScanApp: App {
    var body: some Scene {
        WindowGroup {
            TabView {
                Tab("Dashboard", systemImage: "chart.bar.fill") {
                    DashboardView()
                }

                Tab("Historique", systemImage: "clock.fill") {
                    HistoriqueView()
                }
            }
            .preferredColorScheme(.dark)
        }
        .modelContainer(for: Repas.self)
    }
}
