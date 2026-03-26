import Foundation

struct MemoryPhoto: Codable {
    var id: UUID
    var imagePath: String
    var order: Int

    init(imagePath: String, order: Int) {
        self.id = UUID()
        self.imagePath = imagePath
        self.order = order
    }
}
