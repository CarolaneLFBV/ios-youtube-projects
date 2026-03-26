import Foundation
import MapKit

struct MemoryItem: Codable, Identifiable, Hashable, Sendable {
    var id: String
    var title: String
    var note: String
    var date: Date
    var period: String?
    var tags: [String]
    var latitude: Double
    var longitude: Double
    var cityName: String
    var country: String
    var paletteId: String
    var styleId: String
    var posterImagePath: String?
    var photos: [MemoryPhotoItem]
    var createdAt: Date
    var updatedAt: Date

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }

    var displayDate: String {
        if let period { return period }
        return date.formatted(.dateTime.month(.wide).year())
    }

    var palette: ColorPalette {
        ColorPalette.all.first { $0.id == paletteId } ?? .classic
    }

    var thumbnailPath: String? {
        guard let path = posterImagePath,
              let dotIndex = path.lastIndex(of: ".") else { return nil }
        return String(path[..<dotIndex]) + "_thumb" + String(path[dotIndex...])
    }

    static func == (lhs: MemoryItem, rhs: MemoryItem) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
}

struct MemoryPhotoItem: Codable, Identifiable, Hashable, Sendable {
    var id: UUID
    var imagePath: String
    var order: Int
}

struct PaginatedMemories: Codable, Sendable {
    var memories: [MemoryItem]
    var hasMore: Bool
    var nextCursor: String?
}

struct CreateMemoryRequest: Codable, Sendable {
    var title: String
    var note: String
    var date: Date
    var period: String?
    var tags: [String]
    var latitude: Double
    var longitude: Double
    var cityName: String
    var country: String
    var paletteId: String
    var styleId: String
}

struct UpdateMemoryRequest: Codable, Sendable {
    var title: String?
    var note: String?
    var date: Date?
    var period: String?
    var tags: [String]?
    var paletteId: String?
    var styleId: String?
}
