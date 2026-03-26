import Foundation
import SwiftData

@Model
class Repas {
    var id: UUID
    var nom: String
    var calories: Int
    var proteines: Double
    var glucides: Double
    var lipides: Double
    var dateAjout: Date
    var imageURL: String?
    @Attribute(.externalStorage) var imageData: Data?

    init(nom: String, calories: Int, proteines: Double, glucides: Double, lipides: Double, imageURL: String? = nil, imageData: Data? = nil) {
        self.id = UUID()
        self.nom = nom
        self.calories = calories
        self.proteines = proteines
        self.glucides = glucides
        self.lipides = lipides
        self.dateAjout = Date()
        self.imageURL = imageURL
        self.imageData = imageData
    }
}
