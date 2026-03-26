import Vapor
import JWT
import MongoKitten

struct AuthController: RouteCollection {
    func boot(routes: RoutesBuilder) throws {
        let auth = routes.grouped("auth")
        auth.post("apple", use: signInWithApple)
        let protected = auth.grouped(JWTAuthMiddleware())
        protected.get("me", use: me)
    }

    struct AppleSignInRequest: Content {
        var identityToken: String
        var userId: String
        var email: String?
        var fullName: String?
    }

    struct AuthResponse: Content {
        var token: String
        var user: UserResponse
    }

    struct UserResponse: Content {
        var id: String
        var email: String?
        var name: String?
    }

    func signInWithApple(req: Request) async throws -> AuthResponse {
        let body = try req.content.decode(AppleSignInRequest.self)
        let users = req.mongoDB["users"]

        var user: User
        if let existing = try await users.findOne(["_id": body.userId], as: User.self) {
            user = existing
        } else {
            user = User(appleUserId: body.userId, email: body.email, name: body.fullName)
            try await users.insertEncoded(user)
        }

        let payload = UserPayload(
            sub: .init(value: user._id),
            exp: .init(value: Date().addingTimeInterval(30 * 24 * 3600))
        )
        let token = try req.jwt.sign(payload)

        return AuthResponse(
            token: token,
            user: UserResponse(id: user._id, email: user.email, name: user.name)
        )
    }

    func me(req: Request) async throws -> UserResponse {
        let users = req.mongoDB["users"]
        guard let user = try await users.findOne(["_id": req.userId], as: User.self) else {
            throw Abort(.notFound, reason: "User not found")
        }
        return UserResponse(id: user._id, email: user.email, name: user.name)
    }
}
