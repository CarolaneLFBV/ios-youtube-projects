import CryptoKit
import Foundation

struct Item: Identifiable {
    let id: Int
    let reference: String
    let date: Date
    let hue: Double
}

@Observable
final class ItemStore {

    /// Réglage du poids du BUG #1. Monte ou descends cette valeur si le
    /// lancement n'est pas assez (ou trop) lent sur ton device.
    /// Le poids du lancement = catalogSize × derivationRounds.
    /// 3000 × 247_000 ≈ 740 M de tours ≈ 2,5 s.
    static let catalogSize = 3_000
    static let derivationRounds = 247_000

    var items: [Item] = []

    // ------------------------------------------------------------------
    // FIX #1 — Le travail n'a pas disparu : il a changé de moment ET de
    // thread. L'init ne fait plus rien, donc la première image s'affiche
    // tout de suite ; le catalogue se prépare ensuite, en arrière-plan.
    //
    // Task.detached  → le calcul part sur un thread de fond
    // @MainActor     → le résultat revient sur le thread principal pour
    //                  être écrit dans `items`. Sans lui, ça NE COMPILE PAS
    //                  (« sending 'self.store' risks causing data races »).
    //
    // Résultat : lancement 2,5 s → 143 ms, et le bloc sceneWillConnectTo
    // passe de 2,38 s à 6 ms.
    //
    // À noter : la liste reste vide pendant ~2 s. En production, il faut un
    // indicateur de chargement — sinon on remplace un écran figé par une
    // liste vide.
    // ------------------------------------------------------------------
    init() {}

    @MainActor
    func load() async {
        items = await Task.detached(priority: .userInitiated) {
            ItemStore.buildCatalog()
        }.value
    }

    static func buildCatalog() -> [Item] {
        let start = Date(timeIntervalSinceNow: -60 * 60 * 24 * 200)
        return (0..<catalogSize).map { index in
            Item(
                id: index,
                reference: expensiveReference(for: index),
                date: start.addingTimeInterval(Double(index) * 3600 * 24),
                hue: Double(index % 24) / 24.0
            )
        }
    }

    /// Fabrique la référence d'un article en dérivant sa graine des milliers
    /// de fois. C'est ce genre de préparation (migration, décodage,
    /// dérivation) qu'on laisse traîner au lancement sans y penser.
    ///
    /// Calcul pur, sans allocation : le poids reste le même quel que soit
    /// l'instrument utilisé pour mesurer.
    static func expensiveReference(for index: Int) -> String {
        var seed = UInt64(index &+ 1) &* 0x9E37_79B9_7F4A_7C15
        for _ in 0..<derivationRounds {
            seed ^= seed >> 30
            seed = seed &* 0xBF58_476D_1CE4_E5B9
            seed ^= seed >> 27
            seed = seed &* 0x94D0_49BB_1331_11EB
            seed ^= seed >> 31
        }
        let code = String(seed % 0xFF_FFFF, radix: 16, uppercase: true)
        return "REF-\(code)"
    }
}
