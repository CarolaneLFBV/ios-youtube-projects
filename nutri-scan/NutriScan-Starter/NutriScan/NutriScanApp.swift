import SwiftUI
import SwiftData

@main
struct NutriScanApp: App {
    var body: some Scene {
        WindowGroup {
            // TODO: Creer un TabView avec deux onglets :
            // - Onglet 1 : DashboardView (icone "chart.bar.fill", titre "Dashboard")
            // - Onglet 2 : HistoriqueView (icone "clock.fill", titre "Historique")
            ContentView()
                .preferredColorScheme(.dark)
        }
        // TODO: Ajouter le .modelContainer pour le modele Repas
    }
}

// Vue temporaire — a remplacer par le TabView
struct ContentView: View {
    var body: some View {
        Text("NutriScan — A construire !")
            .font(.title)
            .foregroundStyle(.secondary)
    }
}
