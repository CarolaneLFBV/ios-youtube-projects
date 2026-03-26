import Vapor
import MongoKitten
import JWT

func configure(_ app: Application) async throws {
    app.http.server.configuration.hostname = "0.0.0.0"
    app.http.server.configuration.port = 8080
    app.middleware.use(FileMiddleware(publicDirectory: app.directory.publicDirectory))
    app.routes.defaultMaxBodySize = "20mb"

    guard let mongoURL = Environment.get("MONGODB_URL") else {
        fatalError("MONGODB_URL environment variable is required")
    }
    app.mongoDB = try await MongoDatabase.connect(to: mongoURL)

    guard let jwtSecret = Environment.get("JWT_SECRET") else {
        fatalError("JWT_SECRET environment variable is required")
    }
    app.jwt.signers.use(.hs256(key: jwtSecret))

    try routes(app)
}

extension Application {
    private struct MongoDBKey: StorageKey {
        typealias Value = MongoDatabase
    }

    var mongoDB: MongoDatabase {
        get { storage[MongoDBKey.self]! }
        set { storage[MongoDBKey.self] = newValue }
    }
}

extension Request {
    var mongoDB: MongoDatabase { application.mongoDB }
}
