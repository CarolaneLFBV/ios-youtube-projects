import Vapor
import MongoKitten

struct MemoryController: RouteCollection {
    func boot(routes: RoutesBuilder) throws {
        let protected = routes.grouped(JWTAuthMiddleware())
        let memories = protected.grouped("memories")
        memories.get(use: index)
        memories.post(use: create)
        memories.get(":id", use: show)
        memories.put(":id", use: update)
        memories.delete(":id", use: delete)
    }

    // MARK: - Response Types

    struct MemoryResponse: Content {
        var id: String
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
        var createdAt: Date
        var updatedAt: Date

        init(from memory: Memory) {
            self.id = memory._id
            self.title = memory.title
            self.note = memory.note
            self.date = memory.date
            self.period = memory.period
            self.tags = memory.tags
            self.latitude = memory.latitude
            self.longitude = memory.longitude
            self.cityName = memory.cityName
            self.country = memory.country
            self.paletteId = memory.paletteId
            self.styleId = memory.styleId
            self.posterImagePath = memory.posterImagePath
            self.photos = memory.photos
            self.createdAt = memory.createdAt
            self.updatedAt = memory.updatedAt
        }
    }

    struct PaginatedResponse: Content {
        var memories: [MemoryResponse]
        var hasMore: Bool
        var nextCursor: String?
    }

    struct CreateMemoryMultipart: Content {
        var data: String
        var poster: File
    }

    // MARK: - Helpers

    private func findMemory(in collection: MongoCollection, id: String, userId: String) async throws -> Memory? {
        guard let doc = try await collection.findOne([
            "_id": id,
            "userId": userId
        ]) else {
            return nil
        }
        return try BSONDecoder().decode(Memory.self, from: doc)
    }

    // MARK: - Index (paginated)

    func index(req: Request) async throws -> PaginatedResponse {
        let limit = (try? req.query.get(Int.self, at: "limit")) ?? 20
        let after = try? req.query.get(String.self, at: "after")

        let collection = req.mongoDB["memories"]
        var filter: Document = ["userId": req.userId]

        if let after {
            filter["_id"] = ["$lt": after] as Document
        }

        let fetchLimit = limit + 1
        let cursor = collection.find(filter)
            .sort(["createdAt": -1] as Document)
            .limit(fetchLimit)
            .decode(Memory.self)

        var results: [Memory] = []
        for try await memory in cursor {
            results.append(memory)
        }

        let hasMore = results.count > limit
        if hasMore { results.removeLast() }

        let memoryResponses = results.map { MemoryResponse(from: $0) }
        let nextCursor = hasMore ? memoryResponses.last?.id : nil

        return PaginatedResponse(
            memories: memoryResponses,
            hasMore: hasMore,
            nextCursor: nextCursor
        )
    }

    // MARK: - Create

    func create(req: Request) async throws -> MemoryResponse {
        let multipart = try req.content.decode(CreateMemoryMultipart.self)

        guard multipart.poster.data.readableBytes <= 20 * 1024 * 1024 else {
            throw Abort(.payloadTooLarge, reason: "Poster image must be 20MB or less")
        }

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        guard let jsonData = multipart.data.data(using: .utf8) else {
            throw Abort(.badRequest, reason: "Invalid data JSON")
        }
        let dto = try decoder.decode(CreateMemoryDTO.self, from: jsonData)

        let posterData = Data(buffer: multipart.poster.data)
        let ext = multipart.poster.extension ?? "jpg"
        let posterPath = try FileStorageService.save(
            data: posterData, userId: req.userId, extension: ext, app: req.application
        )

        if let thumbData = FileStorageService.generateThumbnail(from: posterData) {
            let posterFilename = posterPath.components(separatedBy: "/").last ?? "poster.jpg"
            _ = try? FileStorageService.saveThumbnail(
                data: thumbData, userId: req.userId,
                originalFilename: posterFilename, app: req.application
            )
        }

        var memory = Memory(
            title: dto.title, note: dto.note, date: dto.date, period: dto.period,
            tags: dto.tags, latitude: dto.latitude, longitude: dto.longitude,
            cityName: dto.cityName, country: dto.country,
            paletteId: dto.paletteId, styleId: dto.styleId, userId: req.userId
        )
        memory.posterImagePath = posterPath

        let collection = req.mongoDB["memories"]
        try await collection.insertEncoded(memory)

        return MemoryResponse(from: memory)
    }

    // MARK: - Show

    func show(req: Request) async throws -> MemoryResponse {
        guard let id = req.parameters.get("id") else {
            throw Abort(.badRequest, reason: "Invalid memory ID")
        }
        guard let memory = try await findMemory(in: req.mongoDB["memories"], id: id, userId: req.userId) else {
            throw Abort(.notFound, reason: "Memory not found")
        }
        return MemoryResponse(from: memory)
    }

    // MARK: - Update (partial)

    func update(req: Request) async throws -> MemoryResponse {
        guard let id = req.parameters.get("id") else {
            throw Abort(.badRequest, reason: "Invalid memory ID")
        }

        let dto = try req.content.decode(UpdateMemoryDTO.self)
        let collection = req.mongoDB["memories"]

        var setDoc = Document()
        if let title = dto.title { setDoc["title"] = title }
        if let note = dto.note { setDoc["note"] = note }
        if let date = dto.date { setDoc["date"] = date }
        if let period = dto.period { setDoc["period"] = period }
        if let tags = dto.tags {
            var tagsArray = Document(isArray: true)
            for tag in tags { tagsArray.append(tag) }
            setDoc["tags"] = tagsArray
        }
        if let paletteId = dto.paletteId { setDoc["paletteId"] = paletteId }
        if let styleId = dto.styleId { setDoc["styleId"] = styleId }
        setDoc["updatedAt"] = Date()

        guard setDoc.count > 1 else {
            throw Abort(.badRequest, reason: "No fields to update")
        }

        let result = try await collection.updateOne(
            where: ["_id": id, "userId": req.userId],
            to: ["$set": setDoc]
        )

        guard result.updatableCount > 0 else {
            throw Abort(.notFound, reason: "Memory not found")
        }

        guard let updated = try await findMemory(in: collection, id: id, userId: req.userId) else {
            throw Abort(.notFound, reason: "Memory not found")
        }

        return MemoryResponse(from: updated)
    }

    // MARK: - Delete (cascade)

    func delete(req: Request) async throws -> HTTPStatus {
        guard let id = req.parameters.get("id") else {
            throw Abort(.badRequest, reason: "Invalid memory ID")
        }

        let collection = req.mongoDB["memories"]
        guard let memory = try await findMemory(in: collection, id: id, userId: req.userId) else {
            throw Abort(.notFound, reason: "Memory not found")
        }

        if let posterPath = memory.posterImagePath {
            FileStorageService.delete(path: posterPath, app: req.application)
            let thumbPath: String
            if let dotIndex = posterPath.lastIndex(of: ".") {
                thumbPath = String(posterPath[..<dotIndex]) + "_thumb" + String(posterPath[dotIndex...])
            } else {
                thumbPath = posterPath + "_thumb"
            }
            FileStorageService.delete(path: thumbPath, app: req.application)
        }

        for photo in memory.photos {
            FileStorageService.delete(path: photo.imagePath, app: req.application)
        }

        try await collection.deleteOne(where: ["_id": id, "userId": req.userId])

        return .noContent
    }
}
