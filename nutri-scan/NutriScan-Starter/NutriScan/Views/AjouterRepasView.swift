import SwiftUI
import SwiftData
import PhotosUI

// Mode de saisie pour l'ajout de repas
enum ModeSaisie: String, CaseIterable {
    case texte = "Texte"
    case photo = "Photo"
}

struct AjouterRepasView: View {
    // TODO: Ajouter @Environment(\.dismiss) pour fermer la sheet
    // TODO: Ajouter @Environment(\.modelContext) pour sauvegarder
    // TODO: Ajouter @State pour :
    //   - modeSaisie: ModeSaisie (picker texte/photo)
    //   - descriptionRepas: String (texte saisi par l'utilisateur)
    //   - photoItem: PhotosPickerItem? (photo selectionnee)
    //   - photoImage: Image? (apercu de la photo)
    //   - descriptionPhoto: String (description courte du repas photographie)
    //   - isAnalyzing: Bool (pendant l'analyse IA)
    //   - resultat: NutritionResult? (resultat de l'analyse)
    //   - erreur: String? (message d'erreur)
    //   - Les champs editables : nom, calories, proteines, glucides, lipides

    var body: some View {
        NavigationStack {
            ZStack {
                Color.fondPrincipal.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 20) {
                        // TODO: Picker segmente pour choisir entre "Texte" et "Photo"
                        // Utiliser Picker avec .pickerStyle(.segmented)
                        Text("TODO: Picker Texte / Photo")
                            .foregroundStyle(.white)

                        // TODO: Si mode texte :
                        //   - Label "Decris ton repas"
                        //   - TextField multiline avec placeholder
                        //     "Ex: un bol de pates bolognaise avec viande hachee"
                        Text("TODO: Zone de saisie texte")
                            .foregroundStyle(.white)

                        // TODO: Si mode photo :
                        //   - PhotosPicker pour selectionner une image depuis la galerie
                        //   - Afficher l'apercu de la photo selectionnee
                        //   - Icone camera + texte "Prends en photo ton repas"
                        //   - Charger la photo avec photoItem.loadTransferable(type: Image.self)
                        //   - APRES la photo : TextField de description courte
                        //     "Decris brievement ce repas" (ex: poulet grille avec riz)
                        //   - L'analyse se fait sur ce texte (FoundationModels = text-only)
                        Text("TODO: Zone de saisie photo")
                            .foregroundStyle(.white)

                        // TODO: Bouton "Analyser avec Apple Intelligence"
                        // Mode texte : desactive si description vide
                        // Mode photo : desactive si pas de photo OU description photo vide
                        // Pendant l'analyse : ProgressView + texte
                        // L'analyse utilise toujours NutritionAnalyzer.analyser(description:)
                        Text("TODO: Bouton analyser")
                            .foregroundStyle(.white)

                        // TODO: Zone de resultats (apres analyse)
                        // Carte avec champs editables :
                        // nom, calories, proteines, glucides, lipides
                        // Transition animee .move(edge: .bottom).combined(with: .opacity)
                        Text("TODO: Resultats")
                            .foregroundStyle(.white)

                        // TODO: Bouton "Ajouter ce repas"
                        // Visible uniquement quand resultats affiches
                        // Sauvegarde dans SwiftData et dismiss
                        Text("TODO: Bouton ajouter")
                            .foregroundStyle(.white)
                    }
                    .padding()
                }
            }
            .navigationTitle("Nouveau repas")
            .navigationBarTitleDisplayMode(.inline)
            // TODO: Ajouter bouton "Annuler" dans la toolbar
        }
    }
}

#Preview {
    AjouterRepasView()
}
