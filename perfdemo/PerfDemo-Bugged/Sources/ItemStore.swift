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
    // BUG #1 — Tout le catalogue est préparé ICI, dans l'init du store, de
    // façon synchrone. Cet init tourne AVANT que SwiftUI puisse dessiner
    // quoi que ce soit : tant qu'il n'a pas rendu la main, il n'y a pas de
    // première image. L'utilisateur regarde un écran figé.
    //
    // Mesuré par : App Launch
    // Symptôme    : 2,5 s de lancement, dont 2,38 s dans ce seul bloc
    //               (la cible d'Apple est de 400 ms)
    // ------------------------------------------------------------------
    init() {
        items = ItemStore.buildCatalog()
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
