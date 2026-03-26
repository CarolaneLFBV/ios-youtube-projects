import SwiftUI
import SwiftData
import PhotosUI

enum ModeSaisie: String, CaseIterable {
    case texte = "Texte"
    case photo = "Photo"
    case produit = "Produit"
}

struct AjouterRepasView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel = AjouterRepasViewModel()

    var body: some View {
        NavigationStack {
            ZStack {
                Color.fondPrincipal.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 24) {
                        Picker("Mode de saisie", selection: $viewModel.modeSaisie) {
                            ForEach(ModeSaisie.allCases, id: \.self) { mode in
                                Text(mode.rawValue).tag(mode)
                            }
                        }
                        .pickerStyle(.segmented)
                        .padding(.horizontal)

                        switch viewModel.modeSaisie {
                        case .texte:
                            zoneSaisieTexte
                        case .photo:
                            zoneSaisiePhoto
                        case .produit:
                            zoneRechercheProduit
                        }

                        if viewModel.modeSaisie != .produit {
                            boutonAnalyse
                                .padding(.horizontal)
                        }

                        if let erreur = viewModel.erreur {
                            Text(erreur)
                                .font(.callout)
                                .foregroundStyle(.red)
                                .padding(.horizontal)
                        }

                        if viewModel.resultat != nil {
                            zoneResultats
                        }
                    }
                    .padding(.top)
                }
            }
            .navigationTitle("Nouveau repas")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Annuler") { dismiss() }
                }
            }
            .onChange(of: viewModel.modeSaisie) {
                viewModel.resetOnModeChange()
            }
        }
    }

    // MARK: - Zone de saisie texte

    private var zoneSaisieTexte: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Décris ton repas")
                .font(.headline)
                .foregroundStyle(.white)

            TextField(
                "Ex: un bol de pâtes bolognaise avec viande hachée",
                text: $viewModel.descriptionRepas,
                axis: .vertical
            )
            .lineLimit(3...6)
            .textFieldStyle(.plain)
            .padding()
            .background(Color.fondSecondaire)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .foregroundStyle(.white)
        }
        .padding(.horizontal)
    }

    // MARK: - Zone de saisie photo

    private var zoneSaisiePhoto: some View {
        VStack(spacing: 16) {
            if let photoImage = viewModel.photoImage {
                photoImage
                    .resizable()
                    .scaledToFit()
                    .frame(maxHeight: 250)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color.fondCarte, lineWidth: 2)
                    )

                PhotosPicker(selection: $viewModel.photoItem, matching: .images) {
                    Label("Changer la photo", systemImage: "arrow.triangle.2.circlepath")
                        .font(.subheadline)
                        .foregroundStyle(.blue)
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("Décris brièvement ce repas")
                        .font(.subheadline)
                        .foregroundStyle(.gray)

                    TextField(
                        "Ex: poulet grillé avec riz et légumes",
                        text: $viewModel.descriptionPhoto,
                        axis: .vertical
                    )
                    .lineLimit(2...4)
                    .textFieldStyle(.plain)
                    .padding()
                    .background(Color.fondSecondaire)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .foregroundStyle(.white)
                }
            } else {
                PhotosPicker(selection: $viewModel.photoItem, matching: .images) {
                    VStack(spacing: 16) {
                        Image(systemName: "camera.fill")
                            .font(.system(size: 40))
                            .foregroundStyle(.green)
                        Text("Prends en photo ton repas")
                            .font(.headline)
                            .foregroundStyle(.white)
                        Text("Sélectionne une photo depuis ta galerie")
                            .font(.subheadline)
                            .foregroundStyle(.gray)
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 200)
                    .background(Color.fondSecondaire)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                }
            }
        }
        .padding(.horizontal)
    }

    // MARK: - Zone de recherche produit

    private var zoneRechercheProduit: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Rechercher un produit")
                .font(.headline)
                .foregroundStyle(.white)

            HStack(spacing: 8) {
                TextField(
                    "Ex: Nutella, Coca-Cola, Prince...",
                    text: $viewModel.rechercheTexte
                )
                .textFieldStyle(.plain)
                .padding()
                .background(Color.fondSecondaire)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .foregroundStyle(.white)
                .onSubmit {
                    viewModel.lancerRecherche()
                }

                Button {
                    viewModel.lancerRecherche()
                } label: {
                    Group {
                        if viewModel.isSearching {
                            ProgressView().tint(.white)
                        } else {
                            Image(systemName: "magnifyingglass")
                                .font(.title3.bold())
                                .foregroundStyle(.white)
                        }
                    }
                    .frame(width: 44, height: 44)
                }
                .background(viewModel.rechercheTexte.isEmpty ? Color.gray : Color.accentBleu)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .disabled(viewModel.rechercheTexte.isEmpty || viewModel.isSearching)

                if BarcodeScannerView.isSupported {
                    Button {
                        viewModel.showScanner = true
                    } label: {
                        Image(systemName: "barcode.viewfinder")
                            .font(.title3.bold())
                            .foregroundStyle(.white)
                            .frame(width: 44, height: 44)
                    }
                    .background(Color.accentOrange)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
            }

            Text("Données nutritionnelles pour 100g — source OpenFoodFacts")
                .font(.caption)
                .foregroundStyle(.gray)

            if !viewModel.resultatsOFF.isEmpty {
                listeResultatsOFF
            }
        }
        .padding(.horizontal)
        .sheet(isPresented: $viewModel.showScanner) {
            BarcodeScannerView(onBarcodeScanned: { barcode in
                viewModel.rechercherParBarcode(barcode)
            }, isPresented: $viewModel.showScanner)
        }
    }

    private var listeResultatsOFF: some View {
        VStack(spacing: 8) {
            ForEach(viewModel.resultatsOFF) { produit in
                Button {
                    viewModel.selectionnerProduit(produit)
                } label: {
                    ProduitRowView(
                        produit: produit,
                        isSelected: viewModel.produitSelectionne?.id == produit.id
                    )
                }
            }
        }
    }

    // MARK: - Bouton d'analyse

    private var boutonAnalyse: some View {
        Button {
            viewModel.lancerAnalyse()
        } label: {
            HStack {
                if viewModel.isAnalyzing {
                    ProgressView()
                        .tint(.white)
                    Text("Apple Intelligence analyse...")
                } else {
                    Text("✨ Analyser avec Apple Intelligence")
                }
            }
            .font(.headline)
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding()
            .background(viewModel.peutAnalyser ? Color.accentBleu : Color.gray)
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .disabled(!viewModel.peutAnalyser)
    }

    // MARK: - Zone de résultats

    private var zoneResultats: some View {
        VStack(spacing: 16) {
            Text("Résultats de l'analyse")
                .font(.headline)
                .foregroundStyle(.white)

            VStack(spacing: 12) {
                champEditable(titre: "Nom", valeur: $viewModel.nomEditable, numerique: false)
                champEditable(titre: "Calories (kcal)", valeur: $viewModel.caloriesEditable, numerique: true)
                champEditable(titre: "Protéines (g)", valeur: $viewModel.proteinesEditable, numerique: true)
                champEditable(titre: "Glucides (g)", valeur: $viewModel.glucidesEditable, numerique: true)
                champEditable(titre: "Lipides (g)", valeur: $viewModel.lipidesEditable, numerique: true)
            }
            .padding()
            .background(Color.fondCarte)
            .clipShape(RoundedRectangle(cornerRadius: 16))

            Button {
                viewModel.ajouterRepas(context: modelContext)
                dismiss()
            } label: {
                Text("Ajouter ce repas")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.accentVert)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }
        .padding(.horizontal)
        .transition(.move(edge: .bottom).combined(with: .opacity))
    }

    // MARK: - Champ éditable

    @ViewBuilder
    private func champEditable(titre: String, valeur: Binding<String>, numerique: Bool = false) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(titre)
                .font(.caption)
                .foregroundStyle(.gray)

            TextField(titre, text: valeur)
                .textFieldStyle(.plain)
                .keyboardType(numerique ? .numberPad : .default)
                .padding(10)
                .background(Color.fondSecondaire)
                .clipShape(RoundedRectangle(cornerRadius: 8))
                .foregroundStyle(.white)
        }
    }
}
