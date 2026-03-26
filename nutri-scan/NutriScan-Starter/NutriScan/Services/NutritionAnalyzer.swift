import Foundation

// Resultat de l'analyse nutritionnelle
struct NutritionResult: Codable {
    var nom: String
    var calories: Int
    var proteines: Double
    var glucides: Double
    var lipides: Double
}

// Erreurs possibles lors de l'analyse
enum NutritionError: Error, LocalizedError {
    case nonDisponible
    case parseEchec

    var errorDescription: String? {
        switch self {
        case .nonDisponible:
            return "Apple Intelligence n'est pas disponible sur cet appareil"
        case .parseEchec:
            return "Impossible d'analyser la reponse. Essaie de reformuler."
        }
    }
}

// Service d'analyse nutritionnelle via Apple Intelligence
class NutritionAnalyzer {

    // TODO: Implementer la verification de disponibilite
    // Utiliser SystemLanguageModel.default.availability pour verifier
    // Retourner true si .available
    func isAvailable() -> Bool {
        return false
    }

    // TODO: Implementer l'analyse d'un repas decrit en texte naturel
    // 1. Verifier la disponibilite avec isAvailable()
    // 2. Creer une LanguageModelSession()
    // 3. Envoyer un prompt demandant une estimation nutritionnelle en JSON
    // 4. Parser la reponse JSON en NutritionResult
    // 5. Retourner le resultat ou throw une erreur
    func analyser(description: String) async throws -> NutritionResult {
        throw NutritionError.nonDisponible
    }

    // TODO: Implementer l'analyse d'une photo de repas
    // 1. Verifier la disponibilite avec isAvailable()
    // 2. Compresser l'image (UIImage jpegData compressionQuality 0.6)
    // 3. Creer une LanguageModelSession()
    // 4. Creer un LanguageModelImage(data:) avec les donnees JPEG
    // 5. Envoyer le prompt + image avec session.respond(to:with:)
    // 6. Parser la reponse JSON en NutritionResult
    func analyserImage(data: Data) async throws -> NutritionResult {
        throw NutritionError.nonDisponible
    }
}
