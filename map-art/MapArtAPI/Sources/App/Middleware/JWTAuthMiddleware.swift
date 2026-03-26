import Vapor
import JWT

struct UserPayload: JWTPayload {
    var sub: SubjectClaim
    var exp: ExpirationClaim

    func verify(using signer: JWTSigner) throws {
        try exp.verifyNotExpired()
    }
}

struct JWTAuthMiddleware: AsyncMiddleware {
    func respond(to request: Request, chainingTo next: AsyncResponder) async throws -> Response {
        let payload = try request.jwt.verify(as: UserPayload.self)
        request.userId = payload.sub.value
        return try await next.respond(to: request)
    }
}

extension Request {
    private struct UserIdKey: StorageKey {
        typealias Value = String
    }

    var userId: String {
        get { storage[UserIdKey.self] ?? "" }
        set { storage[UserIdKey.self] = newValue }
    }
}
