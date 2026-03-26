import SwiftUI
import SwiftData

struct HistoriqueView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Repas.dateAjout, order: .reverse)
    private var tousLesRepas: [Repas]
    @State private var viewModel = HistoriqueViewModel()

    var body: some View {
        NavigationStack {
            ZStack {
                Color.fondPrincipal.ignoresSafeArea()

                if tousLesRepas.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "clock")
                            .font(.system(size: 48))
                            .foregroundStyle(.gray)
                        Text("Aucun historique pour l'instant")
                            .font(.headline)
                            .foregroundStyle(.gray)
                    }
                } else {
                    List {
                        ForEach(viewModel.repasParJour(from: tousLesRepas), id: \.date) { groupe in
                            Section {
                                ForEach(groupe.repas) { repas in
                                    RepasRowView(repas: repas)
                                        .listRowBackground(Color.fondSecondaire)
                                        .swipeActions(edge: .trailing) {
                                            Button(role: .destructive) {
                                                viewModel.supprimerRepas(repas, context: modelContext)
                                            } label: {
                                                Label("Supprimer", systemImage: "trash")
                                            }
                                        }
                                }
                            } header: {
                                HStack {
                                    Text(viewModel.formaterDate(groupe.date))
                                    Spacer()
                                    Text("\(groupe.repas.reduce(0) { $0 + $1.calories }) kcal")
                                }
                                .foregroundStyle(.gray)
                            }
                        }
                    }
                    .scrollContentBackground(.hidden)
                    .listStyle(.insetGrouped)
                }
            }
            .navigationTitle("Historique")
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
    }
}
