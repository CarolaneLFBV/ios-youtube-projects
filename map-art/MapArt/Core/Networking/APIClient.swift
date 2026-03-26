import Foundation
import UIKit

enum APIError: LocalizedError {
    case networkError
    case serverError(Int)
    case decodingError
    case unauthorized

    var errorDescription: String? {
        switch self {
        case .networkError: "Connexion impossible. Vérifiez votre connexion internet."
        case .serverError: "Une erreur est survenue."
        case .decodingError: "Erreur de données."
        case .unauthorized: "Session expirée."
        }
    }
}

actor APIClient {
    static let shared = APIClient()

    private let baseURL = "http://192.168.1.183:8080"
    private let decoder: JSONDecoder = {
        let d = JSONDecoder()
        d.dateDecodingStrategy = .iso8601
        return d
    }()
    private let encoder: JSONEncoder = {
        let e = JSONEncoder()
        e.dateEncodingStrategy = .iso8601
        return e
    }()

    private func makeRequest(path: String, method: String, body: Data? = nil) async throws -> (Data, HTTPURLResponse) {
        guard let url = URL(string: baseURL + path) else { throw APIError.networkError }
        var request = URLRequest(url: url)
        request.httpMethod = method
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        if let token = KeychainService.getToken() {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        if let body { request.httpBody = body }

        let (data, response): (Data, URLResponse)
        do { (data, response) = try await URLSession.shared.data(for: request) }
        catch { throw APIError.networkError }

        guard let http = response as? HTTPURLResponse else { throw APIError.networkError }
        if http.statusCode == 401 { throw APIError.unauthorized }
        if http.statusCode >= 400 { throw APIError.serverError(http.statusCode) }
        return (data, http)
    }

    func get<T: Decodable>(path: String) async throws -> T {
        let (data, _) = try await makeRequest(path: path, method: "GET")
        do {
            return try decoder.decode(T.self, from: data)
        } catch {
            throw APIError.decodingError
        }
    }

    func post<T: Decodable, B: Encodable>(path: String, body: B) async throws -> T {
        let bodyData = try encoder.encode(body)
        let (data, _) = try await makeRequest(path: path, method: "POST", body: bodyData)
        do {
            return try decoder.decode(T.self, from: data)
        } catch {
            throw APIError.decodingError
        }
    }

    func put<T: Decodable, B: Encodable>(path: String, body: B) async throws -> T {
        let bodyData = try encoder.encode(body)
        let (data, _) = try await makeRequest(path: path, method: "PUT", body: bodyData)
        do {
            return try decoder.decode(T.self, from: data)
        } catch {
            throw APIError.decodingError
        }
    }

    func delete(path: String) async throws {
        _ = try await makeRequest(path: path, method: "DELETE")
    }

    func uploadMultipart<T: Decodable>(
        path: String, jsonData: Data, jsonFieldName: String,
        files: [(name: String, data: Data, mimeType: String)]
    ) async throws -> T {
        guard let url = URL(string: baseURL + path) else { throw APIError.networkError }
        let boundary = UUID().uuidString
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        if let token = KeychainService.getToken() {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        var body = Data()
        // JSON part
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"\(jsonFieldName)\"\r\n".data(using: .utf8)!)
        body.append("Content-Type: application/json\r\n\r\n".data(using: .utf8)!)
        body.append(jsonData)
        body.append("\r\n".data(using: .utf8)!)
        // Files
        for file in files {
            body.append("--\(boundary)\r\n".data(using: .utf8)!)
            body.append("Content-Disposition: form-data; name=\"\(file.name)\"; filename=\"\(UUID().uuidString)\"\r\n".data(using: .utf8)!)
            body.append("Content-Type: \(file.mimeType)\r\n\r\n".data(using: .utf8)!)
            body.append(file.data)
            body.append("\r\n".data(using: .utf8)!)
        }
        body.append("--\(boundary)--\r\n".data(using: .utf8)!)
        request.httpBody = body

        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse else { throw APIError.networkError }
        if http.statusCode == 401 { throw APIError.unauthorized }
        if http.statusCode >= 400 { throw APIError.serverError(http.statusCode) }
        do {
            return try decoder.decode(T.self, from: data)
        } catch {
            throw APIError.decodingError
        }
    }

    func uploadFiles<T: Decodable>(
        path: String,
        files: [(name: String, data: Data, mimeType: String)]
    ) async throws -> T {
        guard let url = URL(string: baseURL + path) else { throw APIError.networkError }
        let boundary = UUID().uuidString
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        if let token = KeychainService.getToken() {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        var body = Data()
        for file in files {
            body.append("--\(boundary)\r\n".data(using: .utf8)!)
            body.append("Content-Disposition: form-data; name=\"\(file.name)\"; filename=\"\(UUID().uuidString).jpg\"\r\n".data(using: .utf8)!)
            body.append("Content-Type: \(file.mimeType)\r\n\r\n".data(using: .utf8)!)
            body.append(file.data)
            body.append("\r\n".data(using: .utf8)!)
        }
        body.append("--\(boundary)--\r\n".data(using: .utf8)!)
        request.httpBody = body

        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse else { throw APIError.networkError }
        if http.statusCode == 401 { throw APIError.unauthorized }
        if http.statusCode >= 400 {
            let responseBody = String(data: data, encoding: .utf8) ?? "no body"
            print("❌ uploadFiles error \(http.statusCode): \(responseBody)")
            throw APIError.serverError(http.statusCode)
        }
        do {
            return try decoder.decode(T.self, from: data)
        } catch {
            throw APIError.decodingError
        }
    }

    nonisolated func imageURL(path: String) -> URL? {
        URL(string: baseURL + "/" + path)
    }
}
