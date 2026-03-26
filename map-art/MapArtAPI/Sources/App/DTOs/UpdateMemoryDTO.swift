import Vapor

struct UpdateMemoryDTO: Content {
    var title: String?
    var note: String?
    var date: Date?
    var period: String?
    var tags: [String]?
    var paletteId: String?
    var styleId: String?
}
