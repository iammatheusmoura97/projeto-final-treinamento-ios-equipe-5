import Foundation

struct BrandService: Sendable {
    private let apiClient: APIClient
    private let useMockAPI: Bool
    private let tokenProvider: @MainActor @Sendable () -> String?

    init(
        apiClient: APIClient = APIClient(),
        useMockAPI: Bool = AppConfiguration.useMockAPI,
        tokenProvider: @escaping @MainActor @Sendable () -> String?
    ) {
        self.apiClient = apiClient
        self.useMockAPI = useMockAPI
        self.tokenProvider = tokenProvider
    }

    func getAllBrands() async throws -> [Brand] {
        if useMockAPI {
            return Self.sampleBrands
        }

        guard let token = tokenProvider() else {
            throw APIError.missingAccessToken
        }

        let dtos: [BrandDTO] = try await apiClient.get(
            path: "/api/brands",
            bearerToken: token
        )
        return dtos.map { $0.toModel() }
    }

    static let sampleBrands: [Brand] = [
        Brand(name: "Netflix", iconName: "netflix-logo", color: "#E50914", type: "netflix"),
        Brand(name: "Spotify", iconName: "spotify-logo", color: "#1DB954", type: "spotify"),
        Brand(name: "YouTube Premium", iconName: "youtube-logo", color: "#FF0000", type: "youtube"),
        Brand(name: "Disney+", iconName: "disney-logo", color: "#113CCF"),
        Brand(name: "Max", iconName: "max-logo", color: "#002BE7"),
        Brand(name: "Adobe", iconName: "adobe-logo", color: "#FA0F00"),
        Brand(name: "AdGuard", iconName: "adguard-logo", color: "#68BC71")
    ]
}

/// Formato retornado por `GET /api/brands`: `{ type, symbol, tintHex }`.
/// Ex.: `{ "type": "Netflix", "symbol": "netflix-logo", "tintHex": "red" }`.
private nonisolated struct BrandDTO: Decodable, Sendable {
    let type: String
    let symbol: String?
    /// Nome da cor (ex.: "red") ou hex ("#E50914").
    let tintHex: String?

    private static let colorNames: [String: String] = [
        "red": "#E50914",
        "green": "#1DB954",
        "blue": "#113CCF",
        "white": "#FFFFFF",
        "black": "#000000",
        "orange": "#FF9500",
        "yellow": "#FFCC00",
        "purple": "#A259FF"
    ]

    @MainActor
    func toModel() -> Brand {
        let raw = tintHex ?? ""
        let color = raw.hasPrefix("#") ? raw : (Self.colorNames[raw.lowercased()] ?? "#6366F1")
        return Brand(
            name: type,
            iconName: symbol ?? "",
            color: color,
            type: type.lowercased()
        )
    }
}
