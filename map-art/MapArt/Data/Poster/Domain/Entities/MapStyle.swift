import Foundation

enum MapStyle: String, CaseIterable, Identifiable {
    case monochrome
    case contrast
    case neon
    case pastel

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .monochrome: "Monochrome"
        case .contrast: "Contrast"
        case .neon: "Neon"
        case .pastel: "Pastel"
        }
    }

    var iconName: String {
        switch self {
        case .monochrome: "circle.lefthalf.filled"
        case .contrast: "circle.righthalf.filled"
        case .neon: "bolt.fill"
        case .pastel: "paintpalette.fill"
        }
    }
}
