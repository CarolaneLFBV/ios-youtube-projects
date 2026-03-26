import Foundation

struct AppUser: Codable, Sendable {
    var id: String
    var email: String?
    var name: String?
}
