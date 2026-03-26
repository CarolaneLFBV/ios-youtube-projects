import Foundation
import Vapor
import CoreGraphics
import ImageIO

enum FileStorageService {
    static func save(data: Data, userId: String, extension ext: String, app: Application) throws -> String {
        let userDir = app.directory.publicDirectory + "uploads/\(userId)/"
        try FileManager.default.createDirectory(atPath: userDir, withIntermediateDirectories: true)
        let filename = UUID().uuidString + ".\(ext)"
        let path = userDir + filename
        try data.write(to: URL(fileURLWithPath: path))
        return "uploads/\(userId)/\(filename)"
    }

    static func saveThumbnail(data: Data, userId: String, originalFilename: String, app: Application) throws -> String {
        let userDir = app.directory.publicDirectory + "uploads/\(userId)/"
        let name = originalFilename.replacingOccurrences(of: ".", with: "_thumb.")
        let path = userDir + name
        try data.write(to: URL(fileURLWithPath: path))
        return "uploads/\(userId)/\(name)"
    }

    static func delete(path: String, app: Application) {
        let fullPath = app.directory.publicDirectory + path
        try? FileManager.default.removeItem(atPath: fullPath)
    }

    static func generateThumbnail(from imageData: Data, maxWidth: Int = 300, maxHeight: Int = 400) -> Data? {
        guard let source = CGImageSourceCreateWithData(imageData as CFData, nil),
              let cgImage = CGImageSourceCreateImageAtIndex(source, 0, nil) else { return nil }

        let width = cgImage.width
        let height = cgImage.height
        let scale = min(Double(maxWidth) / Double(width), Double(maxHeight) / Double(height), 1.0)
        let newWidth = Int(Double(width) * scale)
        let newHeight = Int(Double(height) * scale)

        guard let context = CGContext(
            data: nil, width: newWidth, height: newHeight,
            bitsPerComponent: 8, bytesPerRow: 0,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else { return nil }

        context.interpolationQuality = .high
        context.draw(cgImage, in: CGRect(x: 0, y: 0, width: newWidth, height: newHeight))
        guard let thumbnailImage = context.makeImage() else { return nil }

        let mutableData = NSMutableData()
        guard let destination = CGImageDestinationCreateWithData(mutableData, "public.jpeg" as CFString, 1, nil) else { return nil }
        CGImageDestinationAddImage(destination, thumbnailImage, [kCGImageDestinationLossyCompressionQuality: 0.8] as CFDictionary)
        CGImageDestinationFinalize(destination)

        return mutableData as Data
    }
}
