import Vapor

struct CreateMemoryDTO: Content {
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
