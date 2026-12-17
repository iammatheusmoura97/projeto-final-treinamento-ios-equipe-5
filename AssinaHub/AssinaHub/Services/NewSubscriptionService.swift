import Foundation

struct NewSubscriptionService: Sendable {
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

    func create(_ payload: NewSubscriptionPayload) async throws {
        if useMockAPI {
            try await Task.sleep(for: .milliseconds(400))
            return
        }

        guard let token = await tokenProvider() else {
            throw APIError.missingAccessToken
        }

        let _: CreatedSubscriptionResponse = try await apiClient.post(
            path: "/api/subscriptions",
            body: payload,
            bearerToken: token
        )
    }
}

/// Corpo esperado por `POST /api/subscriptions`.
nonisolated struct NewSubscriptionPayload: Encodable, Sendable {
    let name: String
    let planName: String
    let price: Decimal
    let dueDate: Date
    let category: String
    let brand: BrandPayload
    let billingCycle: String
}

nonisolated struct BrandPayload: Encodable, Sendable {
    let type: String
    let symbol: String?
    let tintHex: Int?

    private static let knownBrands = ["spotify", "netflix", "icloud", "figma", "youtube"]

    init(brand: Brand) {
        let key = brand.iconName.lowercased()
        let nameKey = brand.name.lowercased()
        if let backendType = brand.type?.lowercased(), Self.knownBrands.contains(backendType) {
            type = backendType
            symbol = nil
            tintHex = nil
        } else if brand.type == nil,
                  let known = Self.knownBrands.first(where: { key.hasPrefix($0) || nameKey == $0 }) {
            type = known
            symbol = nil
            tintHex = nil
        } else {
            let cleaned = brand.color.trimmingCharacters(in: CharacterSet(charactersIn: "#"))
            type = "generic"
            symbol = "creditcard.fill"
            tintHex = Int(cleaned, radix: 16) ?? 0x6366F1
        }
    }
}

private nonisolated struct CreatedSubscriptionResponse: Decodable, Sendable {
    let id: String?
}
