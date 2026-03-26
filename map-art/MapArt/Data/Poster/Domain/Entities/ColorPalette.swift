import SwiftUI

struct ColorPalette: Identifiable, Hashable {
    let id: String
    let name: String
    let background: Color
    let roads: Color
    let water: Color
    let accent: Color
    let text: Color

    static let all: [ColorPalette] = [
        .classic, .midnight, .sunset, .ocean, .roseGold, .forest, .neon,
        .lavender, .terracotta, .arctic, .coffee, .cherry
    ]

    // MARK: - Palettes

    static let classic = ColorPalette(
        id: "classic",
        name: "Classic",
        background: Color(hex: "F5F0E8"),
        roads: Color(hex: "2D2D2D"),
        water: Color(hex: "B8D4E3"),
        accent: Color(hex: "E8505B"),
        text: Color(hex: "2D2D2D")
    )

    static let midnight = ColorPalette(
        id: "midnight",
        name: "Midnight",
        background: Color(hex: "1A1A2E"),
        roads: Color(hex: "E0E0E0"),
        water: Color(hex: "16213E"),
        accent: Color(hex: "0F3460"),
        text: Color(hex: "EAEAEA")
    )

    static let sunset = ColorPalette(
        id: "sunset",
        name: "Sunset",
        background: Color(hex: "FFF3E4"),
        roads: Color(hex: "5C3D2E"),
        water: Color(hex: "F4A261"),
        accent: Color(hex: "E76F51"),
        text: Color(hex: "5C3D2E")
    )

    static let ocean = ColorPalette(
        id: "ocean",
        name: "Ocean",
        background: Color(hex: "0B2545"),
        roads: Color(hex: "8DA9C4"),
        water: Color(hex: "134074"),
        accent: Color(hex: "13A89E"),
        text: Color(hex: "EEF4ED")
    )

    static let roseGold = ColorPalette(
        id: "roseGold",
        name: "Rose Gold",
        background: Color(hex: "FDE8E9"),
        roads: Color(hex: "C57B8E"),
        water: Color(hex: "E8B4BC"),
        accent: Color(hex: "D4A574"),
        text: Color(hex: "8E4A5E")
    )

    static let forest = ColorPalette(
        id: "forest",
        name: "Forest",
        background: Color(hex: "1B2D1B"),
        roads: Color(hex: "A8C686"),
        water: Color(hex: "2D4A2D"),
        accent: Color(hex: "6B9F6B"),
        text: Color(hex: "E8E4D8")
    )

    static let neon = ColorPalette(
        id: "neon",
        name: "Neon",
        background: Color(hex: "0D0D0D"),
        roads: Color(hex: "00FF87"),
        water: Color(hex: "1A1A2E"),
        accent: Color(hex: "FF006E"),
        text: Color(hex: "FFFFFF")
    )
    static let lavender = ColorPalette(
        id: "lavender",
        name: "Lavender",
        background: Color(hex: "F0E6F6"),
        roads: Color(hex: "7B5EA7"),
        water: Color(hex: "D4BEE4"),
        accent: Color(hex: "9B72CF"),
        text: Color(hex: "5A3D7A")
    )

    static let terracotta = ColorPalette(
        id: "terracotta",
        name: "Terracotta",
        background: Color(hex: "F2E8DE"),
        roads: Color(hex: "B5651D"),
        water: Color(hex: "DBC4A0"),
        accent: Color(hex: "CC7A3E"),
        text: Color(hex: "6B3A1F")
    )

    static let arctic = ColorPalette(
        id: "arctic",
        name: "Arctic",
        background: Color(hex: "EDF5F7"),
        roads: Color(hex: "5B8FA8"),
        water: Color(hex: "C5DDE6"),
        accent: Color(hex: "3D9CB5"),
        text: Color(hex: "2C5F74")
    )

    static let coffee = ColorPalette(
        id: "coffee",
        name: "Coffee",
        background: Color(hex: "2C1A0E"),
        roads: Color(hex: "C4A47C"),
        water: Color(hex: "3D2B1F"),
        accent: Color(hex: "D4A574"),
        text: Color(hex: "E8D5C0")
    )

    static let cherry = ColorPalette(
        id: "cherry",
        name: "Cherry",
        background: Color(hex: "1A0A0E"),
        roads: Color(hex: "E84060"),
        water: Color(hex: "2D1520"),
        accent: Color(hex: "FF2D55"),
        text: Color(hex: "F5E0E4")
    )
}

// MARK: - Color Hex Extension

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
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
