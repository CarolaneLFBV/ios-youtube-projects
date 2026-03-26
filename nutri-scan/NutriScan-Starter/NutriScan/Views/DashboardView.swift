import SwiftUI
import SwiftData

struct DashboardView: View {
    // TODO: Ajouter @Query pour recuperer les repas du jour
    // Filtrer par date du jour avec un predicat SwiftData
    // TODO: Ajouter @Environment(\.modelContext) pour le contexte SwiftData
    // TODO: Ajouter @State pour controler l'affichage de la sheet d'ajout

    var body: some View {
        NavigationStack {
            ZStack {
                Color.fondPrincipal.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 24) {
                        // TODO: En-tete avec titre "NutriScan" et date du jour
                        // Afficher "X kcal restantes" en sous-titre
                        Text("TODO: En-tete")
                            .foregroundStyle(.white)

                        // TODO: Anneau de progression des calories
                        // Utiliser AnneauProgressionView
                        // Diametre ~220pt, anime avec .spring()
                        Text("TODO: Anneau de progression")
                            .foregroundStyle(.white)

                        // TODO: 3 barres de macros (proteines, glucides, lipides)
                        // Utiliser BarreMacroView pour chaque macro
                        Text("TODO: Barres de macros")
                            .foregroundStyle(.white)

                        // TODO: Liste des repas du jour
                        // Utiliser RepasRowView pour chaque repas
                        // Si vide : message "Aucun repas ajoute aujourd'hui"
                        // Swipe to delete sur chaque ligne
                        Text("TODO: Liste des repas")
                            .foregroundStyle(.white)
                    }
                    .padding()
                }

                // TODO: Bouton flottant (FAB) en bas a droite
                // Rond, vert (#30D158), icone "+" blanc
                // Ouvre la sheet AjouterRepasView
            }
        }
    }
}

#Preview {
    DashboardView()
}
