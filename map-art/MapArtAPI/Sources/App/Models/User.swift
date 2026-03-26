import Foundation

struct User: Codable {
    var _id: String  // Apple userId
    var email: String?
    var name: String?
    var createdAt: Date

    init(appleUserId: String, email: String?, name: String?) {
        self._id = appleUserId
        self.email = email
        self.name = name
        self.createdAt = Date()
    }
}
