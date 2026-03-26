import SwiftUI
import SwiftData

struct HistoriqueView: View {
    // TODO: Ajouter @Query pour recuperer TOUS les repas, tries par date decroissante
    // TODO: Ajouter @Environment(\.modelContext) pour la suppression

    var body: some View {
        NavigationStack {
            ZStack {
                Color.fondPrincipal.ignoresSafeArea()

                // TODO: Liste des repas groupes par date
                // - Grouper les repas par jour (Calendar.current.isDate(_:inSameDayAs:))
                // - Section par jour avec header : date formatee + total calories
                // - Utiliser RepasRowView pour chaque ligne
                // - Swipe to delete
                // - Si vide : message centre "Aucun historique pour l'instant"
                Text("TODO: Liste groupee par date")
                    .foregroundStyle(.white)
            }
            .navigationTitle("Historique")
        }
    }
}

#Preview {
    HistoriqueView()
}
