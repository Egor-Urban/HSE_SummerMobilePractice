// ./FinanceTracker/FinanceTracker/Core/NetworkManager.swift

import Foundation
import OSLog



enum NetworkError: Error {
    case invalidURL
    case unauthorized
    case forbidden
    case serverError(Int)
    case invalidResponse
}


struct DeleteAccountResponse: Decodable {
    let success: Bool
}


final class NetworkManager {
    static let shared = NetworkManager()


    private init() {}


    private let session: URLSession = {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 10
        config.timeoutIntervalForResource = 30

        return URLSession(configuration: config)
    }()


    func get<T: Decodable>(url: String, token: String? = nil) async throws -> T {
        AppLogger.network.debug("[>] GET \(url)")
        let request = try build_request(url: url, method: "GET", token: token)
        let (data, response) = try await session.data(for: request)
        try validate(response)
        let decoded = try JSONDecoder().decode(T.self, from: data)
        if let json = String(data: data, encoding: .utf8) {
            AppLogger.network.debug("[<] Response JSON: \(json)")
        }

        return decoded
    }


    func post<Body: Encodable, Response: Decodable>(url: String, body: Body, token: String? = nil) async throws -> Response {
        AppLogger.network.debug("[>] POST \(url)")
        var request = try build_request(url: url, method: "POST", token: token)
        request.httpBody = try JSONEncoder().encode(body)
        let (data, response) = try await session.data(for: request)
        try validate(response)
        let decoded = try JSONDecoder().decode(Response.self, from: data)
        if let json = String(data: data, encoding: .utf8) {
            AppLogger.network.debug("[<] Response JSON: \(json)")
        }

        return decoded
    }


    func delete<Response: Decodable>(url: String, token: String? = nil) async throws -> Response {
        AppLogger.network.debug("[>] DELETE \(url)")
        let request = try build_request(url: url, method: "DELETE", token: token)
        let (data, response) = try await session.data(for: request)
        try validate(response)
        let decoded = try JSONDecoder().decode(Response.self, from: data)
        if let json = String(data: data, encoding: .utf8) {
            AppLogger.network.debug("[<] Response JSON: \(json)")
        }

        return decoded
    }


    private func build_request(url: String, method: String, token: String?) throws -> URLRequest {
        guard let url = URL(string: url) else {
            throw NetworkError.invalidURL
        }
        var request = URLRequest(url: url)
        request.httpMethod = method
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue("FinanceTracker/1.0", forHTTPHeaderField: "User-Agent")
        if let token {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        return request
    }


    private func validate(_ response: URLResponse) throws {
        guard let http = response as? HTTPURLResponse else {
            throw NetworkError.invalidResponse
        }

        switch http.statusCode {
        case 200...299: return
        case 401: throw NetworkError.unauthorized
        case 403: throw NetworkError.forbidden
        default: throw NetworkError.serverError(http.statusCode)
        }
    }
}
