import Foundation
import UIKit

enum MemoryAPIService {
    static func fetchAll(limit: Int = 20, after: String? = nil) async throws -> PaginatedMemories {
        var path = "/memories?limit=\(limit)"
        if let after { path += "&after=\(after)" }
        return try await APIClient.shared.get(path: path)
    }

    static func fetch(id: String) async throws -> MemoryItem {
        try await APIClient.shared.get(path: "/memories/\(id)")
    }

    static func create(request: CreateMemoryRequest, posterImage: UIImage) async throws -> MemoryItem {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        let jsonData = try encoder.encode(request)
        guard let posterData = posterImage.pngData() else { throw APIError.networkError }
        return try await APIClient.shared.uploadMultipart(
            path: "/memories", jsonData: jsonData, jsonFieldName: "data",
            files: [(name: "poster", data: posterData, mimeType: "image/png")]
        )
    }

    static func update(id: String, request: UpdateMemoryRequest) async throws -> MemoryItem {
        try await APIClient.shared.put(path: "/memories/\(id)", body: request)
    }

    static func delete(id: String) async throws {
        try await APIClient.shared.delete(path: "/memories/\(id)")
    }

    static func uploadPhotos(memoryId: String, images: [UIImage]) async throws {
        var files: [(name: String, data: Data, mimeType: String)] = []
        for (index, image) in images.enumerated() {
            guard let data = image.jpegData(compressionQuality: 0.7) else { continue }
            let resized = ImageCompressor.resize(data: data, maxDimension: 2048)
            files.append((name: "file\(index)", data: resized, mimeType: "image/jpeg"))
        }
        guard !files.isEmpty else { return }
        let _: PhotosResponse = try await APIClient.shared.uploadFiles(
            path: "/memories/\(memoryId)/photos",
            files: files
        )
    }

    static func deletePhoto(id: String) async throws {
        try await APIClient.shared.delete(path: "/photos/\(id)")
    }

    static func fetchTags() async throws -> [TagItem] {
        try await APIClient.shared.get(path: "/tags")
    }
}

struct TagItem: Codable, Identifiable, Hashable, Sendable {
    var tag: String
    var count: Int
    var id: String { tag }
}

struct PhotosResponse: Codable, Sendable {
    var photos: [PhotoResponseItem]
}

struct PhotoResponseItem: Codable, Sendable {
    var id: String
    var imagePath: String
    var order: Int
}

enum ImageCompressor {
    static func resize(data: Data, maxDimension: CGFloat = 2048) -> Data {
        guard let image = UIImage(data: data) else { return data }
        let size = image.size
        guard max(size.width, size.height) > maxDimension else { return data }
        let scale = maxDimension / max(size.width, size.height)
        let newSize = CGSize(width: size.width * scale, height: size.height * scale)
        let renderer = UIGraphicsImageRenderer(size: newSize)
        let resized = renderer.image { _ in image.draw(in: CGRect(origin: .zero, size: newSize)) }
        return resized.jpegData(compressionQuality: 0.7) ?? data
    }
}
