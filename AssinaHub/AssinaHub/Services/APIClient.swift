import Foundation

nonisolated enum APIError: LocalizedError, Sendable {
    case invalidURL
    case missingAccessToken
    case invalidResponse
    case serverError(statusCode: Int, message: String)
    case networkFailure(String)
    case decodingFailure

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            "URL da API inválida."
        case .missingAccessToken:
            "Sessão expirada. Faça login novamente."
        case .invalidResponse:
            "Resposta inválida do servidor."
        case let .serverError(_, message):
            message
        case let .networkFailure(message):
            message
        case .decodingFailure:
            "Não foi possível interpretar os dados recebidos do servidor."
        }
    }
}

nonisolated struct APIClient: Sendable {
    let baseURL: URL
    private let session: URLSession

    init(
        baseURL: URL = AppConfiguration.apiBaseURL,
        session: URLSession = .shared
    ) {
        self.baseURL = baseURL
        self.session = session
    }

    func get<Response: Decodable & Sendable>(
        path: String,
        queryItems: [URLQueryItem] = [],
        bearerToken: String? = nil
    ) async throws -> Response {
        let request = try makeRequest(
            path: path,
            method: "GET",
            queryItems: queryItems,
            bearerToken: bearerToken
        )
        return try await perform(request)
    }

    func post<Body: Encodable & Sendable, Response: Decodable & Sendable>(
        path: String,
        body: Body,
        bearerToken: String? = nil
    ) async throws -> Response {
        var request = try makeRequest(
            path: path,
            method: "POST",
            bearerToken: bearerToken
        )
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try Self.makeEncoder().encode(body)
        return try await perform(request)
    }
    
    func patch<Body: Encodable & Sendable, Response: Decodable & Sendable>(
        path: String,
        body: Body,
        bearerToken: String? = nil
    ) async throws -> Response {

        var request = try makeRequest(
            path: path,
            method: "PATCH",
            bearerToken: bearerToken
        )

        request.setValue(
            "application/json",
            forHTTPHeaderField: "Content-Type"
        )

        request.httpBody = try Self.makeEncoder().encode(body)

        return try await perform(request)
    }
    
    func delete(
        path: String,
        bearerToken: String? = nil
    ) async throws {

        let request = try makeRequest(
            path: path,
            method: "DELETE",
            bearerToken: bearerToken
        )

        let (_, response) = try await session.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }

        guard (200...299).contains(httpResponse.statusCode) else {
            throw APIError.serverError(
                statusCode: httpResponse.statusCode,
                message: "Não foi possível excluir a assinatura."
            )
        }
    }
    
    func put<Body: Encodable & Sendable, Response: Decodable & Sendable>(
        path: String,
        body: Body,
        bearerToken: String? = nil
    ) async throws -> Response {

        var request = try makeRequest(
            path: path,
            method: "PUT",
            bearerToken: bearerToken
        )

        request.setValue(
            "application/json",
            forHTTPHeaderField: "Content-Type"
        )

        request.httpBody = try Self.makeEncoder().encode(body)

        return try await perform(request)
    }

    private func makeRequest(
        path: String,
        method: String,
        queryItems: [URLQueryItem] = [],
        bearerToken: String? = nil
    ) throws -> URLRequest {
        let normalizedPath = path.hasPrefix("/") ? String(path.dropFirst()) : path
        let endpointURL = baseURL.appendingPathComponent(normalizedPath)

        guard var components = URLComponents(url: endpointURL, resolvingAgainstBaseURL: false) else {
            throw APIError.invalidURL
        }
        if !queryItems.isEmpty {
            components.queryItems = queryItems
        }
        guard let url = components.url else {
            throw APIError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = method
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        if let bearerToken {
            request.setValue("Bearer \(bearerToken)", forHTTPHeaderField: "Authorization")
        }
        return request
    }

    private func perform<Response: Decodable & Sendable>(
        _ request: URLRequest
    ) async throws -> Response {
        let data: Data
        let response: URLResponse

        do {
            (data, response) = try await session.data(for: request)
        } catch is CancellationError {
            throw CancellationError()
        } catch let urlError as URLError {
            throw APIError.networkFailure(Self.userFriendlyNetworkMessage(for: urlError))
        } catch {
            throw APIError.networkFailure("Não foi possível conectar ao servidor.")
        }

        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }
        
#if DEBUG
let hasAuthorization = request.value(
    forHTTPHeaderField: "Authorization"
) != nil

print(
    "[API] \(request.httpMethod ?? "?") \(request.url?.path ?? "?") " +
    "HTTP \(httpResponse.statusCode) | Authorization presente: \(hasAuthorization)"
)
#endif


        guard (200...299).contains(httpResponse.statusCode) else {
            let serverMessage = (try? JSONDecoder().decode(APIErrorEnvelope.self, from: data))?.error.message
            let message = serverMessage ?? "Erro no servidor (HTTP \(httpResponse.statusCode))."
            throw APIError.serverError(statusCode: httpResponse.statusCode, message: message)
        }

        do {
            return try Self.makeDecoder().decode(Response.self, from: data)
        } catch {
            throw APIError.decodingFailure
        }
    }

    private static func makeEncoder() -> JSONEncoder {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        return encoder
    }

    private static func makeDecoder() -> JSONDecoder {
        let decoder = JSONDecoder()
        // O backend (Node/Mongoose) envia datas ISO 8601 com milissegundos (.000Z),
        // que a estratégia padrão .iso8601 do Foundation não aceita.
        decoder.dateDecodingStrategy = .custom { decoder in
            let container = try decoder.singleValueContainer()
            let raw = try container.decode(String.self)

            let withFractional = ISO8601DateFormatter()
            withFractional.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
            if let date = withFractional.date(from: raw) {
                return date
            }

            let standard = ISO8601DateFormatter()
            standard.formatOptions = [.withInternetDateTime]
            if let date = standard.date(from: raw) {
                return date
            }

            throw DecodingError.dataCorruptedError(
                in: container,
                debugDescription: "Data ISO 8601 inválida: \(raw)"
            )
        }
        return decoder
    }

    private static func userFriendlyNetworkMessage(for error: URLError) -> String {
        switch error.code {
        case .cannotConnectToHost, .cannotFindHost:
            "Não foi possível conectar ao servidor local (\(AppConfiguration.apiBaseURL.absoluteString))."
        case .timedOut:
            "O servidor demorou para responder. Tente novamente."
        case .notConnectedToInternet:
            "Sem conexão com a internet."
        default:
            "Erro de rede: \(error.localizedDescription)"
        }
    }
}

private nonisolated struct APIErrorEnvelope: Decodable, Sendable {
    struct Body: Decodable, Sendable {
        let code: String?
        let message: String
    }

    let error: Body
}
