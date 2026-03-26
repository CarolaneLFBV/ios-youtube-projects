import Vapor
import MongoKitten

struct PhotoController: RouteCollection {
    func boot(routes: RoutesBuilder) throws {
        let protected = routes.grouped(JWTAuthMiddleware())
        protected.post("memories", ":memoryId", "photos", use: uploadPhotos)
        protected.delete("photos", ":photoId", use: deletePhoto)
        protected.get("tags", use: tags)
    }

    // MARK: - Upload Photos

    struct PhotoResponse: Content {
        var id: String
        var imagePath: String
        var order: Int
    }

    struct PhotosUploadResponse: Content {
        var photos: [PhotoResponse]
    }

    func uploadPhotos(req: Request) async throws -> PhotosUploadResponse {
        guard let memoryId = req.parameters.get("memoryId") else {
            throw Abort(.badRequest, reason: "Invalid memory ID")
        }

        let collection = req.mongoDB["memories"]

        guard let doc = try await collection.findOne([
            "_id": memoryId,
            "userId": req.userId
        ]) else {
            throw Abort(.notFound, reason: "Memory not found")
        }

        let memory = try BSONDecoder().decode(Memory.self, from: doc)

        // Lire le body complet et parser le multipart manuellement
        guard let contentType = req.headers.contentType,
              let boundary = contentType.parameters["boundary"] else {
            throw Abort(.badRequest, reason: "Missing multipart boundary")
        }

        guard let bodyData = req.body.data else {
            throw Abort(.badRequest, reason: "Empty body")
        }

        let rawData = Data(buffer: bodyData)
        let parts = try MultipartParser.parse(data: rawData, boundary: boundary)

        guard !parts.isEmpty else {
            throw Abort(.badRequest, reason: "No files provided")
        }

        var currentOrder = memory.photos.count
        var newPhotos: [MemoryPhoto] = []

        for part in parts {
            let ext = "jpg"
            let path = try FileStorageService.save(
                data: part.data, userId: req.userId, extension: ext, app: req.application
            )
            let photo = MemoryPhoto(imagePath: path, order: currentOrder)
            newPhotos.append(photo)
            currentOrder += 1
        }

        let encoder = BSONEncoder()
        let encodedPhotos: [Primitive] = try newPhotos.map { photo in
            try encoder.encode(photo) as Primitive
        }

        var eachArray = Document(isArray: true)
        for encoded in encodedPhotos {
            eachArray.append(encoded)
        }

        try await collection.updateOne(
            where: ["_id": memoryId, "userId": req.userId],
            to: [
                "$push": ["photos": ["$each": eachArray] as Document] as Document,
                "$set": ["updatedAt": Date()] as Document
            ]
        )

        let responses = newPhotos.map { photo in
            PhotoResponse(id: photo.id.uuidString, imagePath: photo.imagePath, order: photo.order)
        }

        return PhotosUploadResponse(photos: responses)
    }

    // MARK: - Delete Photo

    func deletePhoto(req: Request) async throws -> HTTPStatus {
        guard let photoId = req.parameters.get("photoId") else {
            throw Abort(.badRequest, reason: "Invalid photo ID")
        }

        let collection = req.mongoDB["memories"]

        // Find all memories for this user and check photos
        let cursor = collection.find(["userId": req.userId]).decode(Memory.self)
        var targetMemory: Memory?
        var targetPhoto: MemoryPhoto?

        for try await memory in cursor {
            if let photo = memory.photos.first(where: { $0.id.uuidString == photoId }) {
                targetMemory = memory
                targetPhoto = photo
                break
            }
        }

        guard let memory = targetMemory, let photo = targetPhoto else {
            throw Abort(.notFound, reason: "Photo not found")
        }

        FileStorageService.delete(path: photo.imagePath, app: req.application)

        // Pull photo from embedded array by matching the id field
        try await collection.updateOne(
            where: ["_id": memory._id, "userId": req.userId],
            to: [
                "$pull": ["photos": ["id": photo.id.uuidString] as Document] as Document,
                "$set": ["updatedAt": Date()] as Document
            ]
        )

        return .noContent
    }

    // MARK: - Tags Aggregation

    struct TagCount: Content {
        var tag: String
        var count: Int
    }

    func tags(req: Request) async throws -> [TagCount] {
        let collection = req.mongoDB["memories"]

        let pipeline = collection.buildAggregate {
            Match(where: ["userId": req.userId])
            Unwind(fieldPath: "$tags")
            Group([
                "_id": "$tags",
                "count": ["$sum": Int32(1)] as Document
            ])
            Sort(by: "count", direction: .descending)
        }

        var results: [TagCount] = []
        for try await doc in pipeline {
            if let tag = doc["_id"] as? String,
               let count = doc["count"] as? Int32 {
                results.append(TagCount(tag: tag, count: Int(count)))
            } else if let tag = doc["_id"] as? String,
                      let count = doc["count"] as? Int {
                results.append(TagCount(tag: tag, count: count))
            }
        }

        return results
    }
}
