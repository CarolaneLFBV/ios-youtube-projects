import SwiftUI
import SwiftData

@Observable
class HistoriqueViewModel {

    func repasParJour(from tousLesRepas: [Repas]) -> [(date: Date, repas: [Repas])] {
        let groupes = Dictionary(grouping: tousLesRepas) { repas in
            Calendar.current.startOfDay(for: repas.dateAjout)
        }
        return groupes
            .map { (date: $0.key, repas: $0.value) }
            .sorted { $0.date > $1.date }
    }

    func formaterDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "fr_FR")
        formatter.dateFormat = "EEEE d MMMM"
        return formatter.string(from: date).capitalized
    }

    func supprimerRepas(_ repas: Repas, context: ModelContext) {
        context.delete(repas)
    }
}
