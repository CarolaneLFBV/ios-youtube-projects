import Foundation

struct Memory: Codable {
    var _id: String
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
    var photos: [MemoryPhoto]
    var userId: String
    var createdAt: Date
    var updatedAt: Date

    init(
        title: String, note: String, date: Date, period: String?,
        tags: [String], latitude: Double, longitude: Double,
        cityName: String, country: String, paletteId: String,
        styleId: String, userId: String
    ) {
        self._id = UUID().uuidString
        self.title = title
        self.note = note
        self.date = date
        self.period = period
        self.tags = tags
        self.latitude = latitude
        self.longitude = longitude
        self.cityName = cityName
        self.country = country
        self.paletteId = paletteId
        self.styleId = styleId
        self.posterImagePath = nil
        self.photos = []
        self.userId = userId
        self.createdAt = Date()
        self.updatedAt = Date()
    }
}
