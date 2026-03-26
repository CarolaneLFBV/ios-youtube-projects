import SwiftUI
import SwiftData

@Observable
class DashboardViewModel {
    var showAjouterRepas = false

    func repasDuJour(from tousLesRepas: [Repas]) -> [Repas] {
        let debutJour = Calendar.current.startOfDay(for: Date())
        return tousLesRepas.filter { $0.dateAjout >= debutJour }
    }

    func totalCalories(from repas: [Repas]) -> Int {
        repas.reduce(0) { $0 + $1.calories }
    }

    func totalProteines(from repas: [Repas]) -> Double {
        repas.reduce(0) { $0 + $1.proteines }
    }

    func totalGlucides(from repas: [Repas]) -> Double {
        repas.reduce(0) { $0 + $1.glucides }
    }

    func totalLipides(from repas: [Repas]) -> Double {
        repas.reduce(0) { $0 + $1.lipides }
    }

    func caloriesRestantes(from repas: [Repas]) -> Int {
        max(OBJECTIF_CALORIES - totalCalories(from: repas), 0)
    }

    var dateFormatee: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "fr_FR")
        formatter.dateFormat = "EEEE d MMMM"
        return formatter.string(from: Date()).capitalized
    }

    func supprimerRepas(_ repas: Repas, context: ModelContext) {
        context.delete(repas)
    }
}
