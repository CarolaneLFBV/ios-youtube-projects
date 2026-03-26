import SwiftUI

// Objectifs nutritionnels quotidiens
let OBJECTIF_CALORIES = 2000
let OBJECTIF_PROTEINES = 150.0  // grammes
let OBJECTIF_GLUCIDES = 250.0   // grammes
let OBJECTIF_LIPIDES = 65.0     // grammes

// Couleurs du design system
extension Color {
    static let fondPrincipal = Color(hex: "1C1C1E")
    static let fondSecondaire = Color(hex: "2C2C2E")
    static let fondCarte = Color(hex: "3A3A3C")
    static let accentVert = Color(hex: "30D158")
    static let accentBleu = Color(hex: "0A84FF")
    static let accentOrange = Color(hex: "FF9F0A")
    static let accentRose = Color(hex: "FF375F")
}

// Extension pour creer des couleurs a partir de hex
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
