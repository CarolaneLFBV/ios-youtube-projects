import SwiftUI
import SwiftData
import PhotosUI

@MainActor
@Observable
class AjouterRepasViewModel {
    // Mode de saisie
    var modeSaisie: ModeSaisie = .texte

    // Saisie texte
    var descriptionRepas = ""

    // Saisie photo
    var photoItem: PhotosPickerItem? {
        didSet { chargerPhoto() }
    }
    var photoImage: Image?
    var photoData: Data?
    var descriptionPhoto = ""

    // État de l'analyse
    var isAnalyzing = false
    var resultat: NutritionResult?
    var erreur: String?

    // Champs éditables après analyse
    var nomEditable = ""
    var caloriesEditable = ""
    var proteinesEditable = ""
    var glucidesEditable = ""
    var lipidesEditable = ""

    // Recherche OpenFoodFacts
    var rechercheTexte = ""
    var isSearching = false
    var resultatsOFF: [OFFProduit] = []
    var produitSelectionne: OFFProduit?
    var showScanner = false

    // MARK: - Computed

    var peutAnalyser: Bool {
        if isAnalyzing { return false }
        switch modeSaisie {
        case .texte: return !descriptionRepas.isEmpty
        case .photo: return photoImage != nil && !descriptionPhoto.isEmpty
        case .produit: return false
        }
    }

    private var descriptionPourAnalyse: String {
        switch modeSaisie {
        case .texte: return descriptionRepas
        case .photo: return descriptionPhoto
        case .produit: return ""
        }
    }

    // MARK: - Actions

    func resetOnModeChange() {
        resultat = nil
        erreur = nil
        resultatsOFF = []
        produitSelectionne = nil
    }

    /// Taille max de l'image stockée (2 Mo)
    private let maxImageSize = 2 * 1024 * 1024

    func chargerPhoto() {
        guard let photoItem else { return }

        Task { @MainActor in
            if let data = try? await photoItem.loadTransferable(type: Data.self),
               let uiImage = UIImage(data: data) {
                // Compresser en JPEG et limiter la taille
                var quality: CGFloat = 0.8
                var compressed = uiImage.jpegData(compressionQuality: quality)
                while let c = compressed, c.count > maxImageSize, quality > 0.1 {
                    quality -= 0.1
                    compressed = uiImage.jpegData(compressionQuality: quality)
                }
                photoData = compressed
                photoImage = Image(uiImage: uiImage)
            }
        }
    }

    func rechercherParBarcode(_ barcode: String) {
        isSearching = true
        erreur = nil
        resultatsOFF = []
        produitSelectionne = nil
        resultat = nil

        Task { @MainActor in
            do {
                let produit = try await OpenFoodFactsService.rechercherParBarcode(barcode)
                resultatsOFF = [produit]
                selectionnerProduit(produit)
            } catch {
                erreur = error.localizedDescription
            }
            isSearching = false
        }
    }

    func lancerRecherche() {
        isSearching = true
        erreur = nil
        produitSelectionne = nil
        resultat = nil

        Task { @MainActor in
            do {
                resultatsOFF = try await OpenFoodFactsService.rechercher(terme: rechercheTexte)
            } catch {
                erreur = error.localizedDescription
                resultatsOFF = []
            }
            isSearching = false
        }
    }

    func selectionnerProduit(_ produit: OFFProduit) {
        produitSelectionne = produit

        let nom = if let marque = produit.marque, !marque.isEmpty {
            "\(produit.nom) (\(marque))"
        } else {
            produit.nom
        }

        nomEditable = nom
        caloriesEditable = "\(produit.calories)"
        proteinesEditable = "\(produit.proteines)"
        glucidesEditable = "\(produit.glucides)"
        lipidesEditable = "\(produit.lipides)"

        withAnimation(.spring()) {
            resultat = NutritionResult(
                nom: nom,
                calories: produit.calories,
                proteines: produit.proteines,
                glucides: produit.glucides,
                lipides: produit.lipides
            )
        }
    }

    func lancerAnalyse() {
        isAnalyzing = true
        erreur = nil

        Task { @MainActor in
            do {
                let result = try await NutritionAnalyzer.analyser(description: descriptionPourAnalyse)

                nomEditable = result.nom
                caloriesEditable = "\(result.calories)"
                proteinesEditable = "\(result.proteines)"
                glucidesEditable = "\(result.glucides)"
                lipidesEditable = "\(result.lipides)"

                withAnimation(.spring()) {
                    resultat = result
                }
            } catch {
                erreur = error.localizedDescription
            }

            isAnalyzing = false
        }
    }

    func ajouterRepas(context: ModelContext) {
        let nom = nomEditable.isEmpty ? "Repas" : String(nomEditable.prefix(200))
        let calories = max(0, min(Int(caloriesEditable) ?? 0, 10000))
        let proteines = max(0, min(Double(proteinesEditable) ?? 0, 1000))
        let glucides = max(0, min(Double(glucidesEditable) ?? 0, 1000))
        let lipides = max(0, min(Double(lipidesEditable) ?? 0, 1000))

        let repas = Repas(
            nom: nom,
            calories: calories,
            proteines: proteines,
            glucides: glucides,
            lipides: lipides,
            imageURL: produitSelectionne?.imageURL,
            imageData: modeSaisie == .photo ? photoData : nil
        )

        context.insert(repas)
    }
}
