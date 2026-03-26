import Vapor

func routes(_ app: Application) throws {
    app.get { req async in "MapArt API is running" }

    try app.register(collection: AuthController())
    try app.register(collection: MemoryController())
    try app.register(collection: PhotoController())
}
