
import Foundation

enum APIError: LocalizedError {
    case invalidURL
    case networkError(Error)
    case httpError(Int)
    case decodingError(Error)
    case noData
    case unauthorized
    case serverMessage(String)

    var errorDescription: String? {
        switch self {
        case .invalidURL:              return "URL inválida."
        case .networkError(let e):     return "Error de red: \(e.localizedDescription)"
        case .httpError(let code):     return "Error HTTP \(code)."
        case .decodingError(let e):    return "Error al procesar respuesta: \(e.localizedDescription)"
        case .noData:                  return "Sin datos."
        case .unauthorized:            return "Sesión expirada. Inicia sesión nuevamente."
        case .serverMessage(let msg):  return msg
        }
    }
}

final class APIClient {
    static let shared = APIClient()
    private init() {}

    private var authToken: String?

    func setToken(_ token: String?) {
        authToken = token
    }

    // MARK: - Generic GET
    func get<T: Decodable>(_ endpoint: APIEndpoint) async throws -> T {
        let request = try buildRequest(endpoint, method: "GET")
        return try await perform(request)
    }

    // MARK: - Generic POST
    func post<T: Decodable, B: Encodable>(_ endpoint: APIEndpoint, body: B) async throws -> T {
        var request = try buildRequest(endpoint, method: "POST")
        let encoder = JSONEncoder(); encoder.keyEncodingStrategy = .convertToSnakeCase
        request.httpBody = try encoder.encode(body)
        return try await perform(request)
    }

    // MARK: - Generic PUT
    func put<T: Decodable, B: Encodable>(_ endpoint: APIEndpoint, body: B) async throws -> T {
        var request = try buildRequest(endpoint, method: "PUT")
        let encoder = JSONEncoder(); encoder.keyEncodingStrategy = .convertToSnakeCase
        request.httpBody = try encoder.encode(body)
        return try await perform(request)
    }

    // MARK: - Generic DELETE
    func delete(_ endpoint: APIEndpoint) async throws {
        let request = try buildRequest(endpoint, method: "DELETE")
        let (_, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse else { throw APIError.noData }
        if http.statusCode == 401 { throw APIError.unauthorized }
        guard (200..<300).contains(http.statusCode) else { throw APIError.httpError(http.statusCode) }
    }

    // MARK: - Helpers
    private func buildRequest(_ endpoint: APIEndpoint, method: String) throws -> URLRequest {
        guard let url = URL(string: endpoint.path) else { throw APIError.invalidURL }
        var request = URLRequest(url: url, timeoutInterval: 30)
        request.httpMethod = method
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        if let token = authToken {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        return request
    }

    private func perform<T: Decodable>(_ request: URLRequest) async throws -> T {
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            guard let http = response as? HTTPURLResponse else { throw APIError.noData }
            if http.statusCode == 401 { throw APIError.unauthorized }
            guard (200..<300).contains(http.statusCode) else {
                if let msg = extractServerMessage(from: data) {
                    throw APIError.serverMessage(msg)
                }
                throw APIError.httpError(http.statusCode)
            }
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            decoder.keyDecodingStrategy = .convertFromSnakeCase
            do {
                // El API normalmente envuelve todo en { success, message, data }.
                // Intentamos desenvolver el campo "data" automáticamente.
                let wrapper = try decoder.decode(APIResponse<T>.self, from: data)
                if let value = wrapper.data {
                    return value
                }
                throw APIError.serverMessage(wrapper.message ?? "La respuesta del servidor no contiene datos.")
            } catch let apiError as APIError {
                throw apiError
            } catch let wrapperError {
                // Fallback: algunos endpoints podrían no usar el envoltorio.
                if let direct = try? decoder.decode(T.self, from: data) {
                    return direct
                }
                // Si ambos fallan, exponemos el error real (normalmente el del envoltorio)
                // para poder diagnosticar el problema en lugar de un mensaje genérico.
                throw APIError.decodingError(wrapperError)
            }
        } catch let error as APIError {
            throw error
        } catch {
            throw APIError.networkError(error)
        }
    }

    private func extractServerMessage(from data: Data) -> String? {
        guard
            let object = try? JSONSerialization.jsonObject(with: data),
            let json = object as? [String: Any]
        else {
            return String(data: data, encoding: .utf8)?
                .trimmingCharacters(in: .whitespacesAndNewlines)
                .nilIfEmpty
        }

        for key in ["message", "error", "detail", "title"] {
            if let message = json[key] as? String, !message.isEmpty {
                return message
            }
        }

        if let errors = json["errors"] as? [String: Any] {
            let messages = errors.values.flatMap { value -> [String] in
                if let message = value as? String { return [message] }
                return value as? [String] ?? []
            }
            if !messages.isEmpty {
                return messages.joined(separator: "\n")
            }
        }

        return nil
    }
}

private extension String {
    var nilIfEmpty: String? { isEmpty ? nil : self }
}
