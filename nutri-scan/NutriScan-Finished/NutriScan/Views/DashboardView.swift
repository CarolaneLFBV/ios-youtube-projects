import SwiftUI
import SwiftData

struct DashboardView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Repas.dateAjout, order: .reverse)
    private var tousLesRepas: [Repas]
    @State private var viewModel = DashboardViewModel()

    private var repasDuJour: [Repas] {
        viewModel.repasDuJour(from: tousLesRepas)
    }

    var body: some View {
        ZStack {
            Color.fondPrincipal.ignoresSafeArea()

            ScrollView {
                VStack(spacing: 24) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("NutriScan")
                            .font(.largeTitle.bold())
                            .foregroundStyle(.white)
                        Text(viewModel.dateFormatee)
                            .font(.subheadline)
                            .foregroundStyle(.gray)
                        Text("\(viewModel.caloriesRestantes(from: repasDuJour)) kcal restantes")
                            .font(.subheadline)
                            .foregroundStyle(.gray)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal)

                    AnneauProgressionView(caloriesConsommees: viewModel.totalCalories(from: repasDuJour))

                    VStack(spacing: 16) {
                        BarreMacroView(nom: "Protéines", valeur: viewModel.totalProteines(from: repasDuJour), objectif: OBJECTIF_PROTEINES, couleur: .accentBleu)
                        BarreMacroView(nom: "Glucides", valeur: viewModel.totalGlucides(from: repasDuJour), objectif: OBJECTIF_GLUCIDES, couleur: .accentOrange)
                        BarreMacroView(nom: "Lipides", valeur: viewModel.totalLipides(from: repasDuJour), objectif: OBJECTIF_LIPIDES, couleur: .accentRose)
                    }
                    .padding(.horizontal)

                    VStack(alignment: .leading, spacing: 12) {
                        Text("Repas du jour")
                            .font(.title3.bold())
                            .foregroundStyle(.white)
                            .padding(.horizontal)

                        if repasDuJour.isEmpty {
                            Text("Aucun repas ajouté aujourd'hui")
                                .foregroundStyle(.gray)
                                .frame(maxWidth: .infinity, alignment: .center)
                                .padding(.vertical, 32)
                        } else {
                            ForEach(repasDuJour) { repas in
                                RepasRowView(repas: repas)
                                    .padding(.horizontal)
                                    .contextMenu {
                                        Button(role: .destructive) {
                                            viewModel.supprimerRepas(repas, context: modelContext)
                                        } label: {
                                            Label("Supprimer", systemImage: "trash")
                                        }
                                    }
                            }
                        }
                    }

                    Spacer(minLength: 80)
                }
                .padding(.top)
            }

            VStack {
                Spacer()
                HStack {
                    Spacer()
                    Button {
                        viewModel.showAjouterRepas = true
                    } label: {
                        Image(systemName: "plus")
                            .font(.title2.bold())
                            .foregroundStyle(.white)
                            .frame(width: 60, height: 60)
                            .background(Color.accentVert)
                            .clipShape(Circle())
                            .shadow(color: .accentVert.opacity(0.4), radius: 8, y: 4)
                    }
                    .padding(.trailing, 24)
                    .padding(.bottom, 24)
                }
            }
        }
        .sheet(isPresented: $viewModel.showAjouterRepas) {
            AjouterRepasView()
        }
    }
}
