import Foundation

protocol AnalyticsServicing: Sendable {
    /// Assinaturas ativas usadas no cálculo de categorias e dica inteligente.
    func fetchActiveSubscriptions() async throws -> [Subscription]
    /// Gasto mensal dos últimos `months` meses, do mais antigo para o mês atual.
    func fetchSpendingHistory(months: Int) async throws -> [MonthlySpending]
}

/// Endpoints do back-end (assina-hub-back) consumidos pela tela de Analytics.
nonisolated enum AnalyticsEndpoint {
    static let login = "/api/auth/login"
    static let subscriptions = "/api/subscriptions"
    static let spendingHistory = "/api/dashboard/spending-history"
}

/// Decide quando a tela de Analytics deve recorrer aos dados de mock.
nonisolated enum AnalyticsFallbackPolicy {
    /// `true` quando o servidor está inacessível ou falhou internamente (HTTP 5xx).
    /// Erros como 401, 404 ou 400 não disparam o mock.
    static func shouldUseMock(for error: Error) -> Bool {
        guard let apiError = error as? APIError else { return false }
        switch apiError {
        case let .serverError(statusCode, _):
            return statusCode >= 500
        case .networkFailure, .invalidResponse:
            return true
        case .invalidURL, .missingAccessToken, .decodingFailure:
            return false
        }
    }

    static func noticeMessage(for error: Error) -> String {
        if case let APIError.serverError(statusCode, _) = error {
            return "O servidor retornou um erro interno (HTTP \(statusCode)). Exibindo dados de demonstração (mock)."
        }
        return "Não foi possível conectar ao servidor. Exibindo dados de demonstração (mock)."
    }
}

struct AnalyticsService: AnalyticsServicing {
    static let defaultBaseURL = URL(string: "https://assina-hub-back.onrender.com")!

    private let apiClient: APIClient
    private let sessionManager: AnalyticsSessionManager

    init(
        baseURL: URL = Self.defaultBaseURL,
        session: URLSession = .shared,
        tokenProvider: @escaping @MainActor @Sendable () -> String? = { nil }
    ) {
        let client = APIClient(baseURL: baseURL, session: session)
        self.apiClient = client
        self.sessionManager = AnalyticsSessionManager(
            apiClient: client,
            baseURL: baseURL,
            tokenProvider: tokenProvider
        )
    }

    func fetchActiveSubscriptions() async throws -> [Subscription] {
        let dtos: [AnalyticsSubscriptionDTO] = try await performAuthenticated { token in
            try await apiClient.get(
                path: AnalyticsEndpoint.subscriptions,
                queryItems: [URLQueryItem(name: "isActive", value: "true")],
                bearerToken: token
            )
        }
        return dtos.map { $0.toModel() }
    }

    func fetchSpendingHistory(months: Int) async throws -> [MonthlySpending] {
        let dtos: [AnalyticsMonthlySpendingDTO] = try await performAuthenticated { token in
            try await apiClient.get(
                path: AnalyticsEndpoint.spendingHistory,
                queryItems: [URLQueryItem(name: "months", value: String(months))],
                bearerToken: token
            )
        }
        return dtos.map { $0.toModel() }
    }

    private func performAuthenticated<Response: Sendable>(
        _ operation: (String) async throws -> Response
    ) async throws -> Response {
        let resolution = try await sessionManager.resolveToken()
        do {
            return try await operation(resolution.token)
        } catch let APIError.serverError(statusCode, _)
            where statusCode == 401 && resolution.isDemoFallback {
            // Reautentica uma vez caso o token demo em cache tenha expirado no servidor.
            await sessionManager.invalidateDemoToken(matching: resolution.token)
            let refreshed = try await sessionManager.resolveToken()
            return try await operation(refreshed.token)
        }
    }
}

private actor AnalyticsSessionManager {
    private static let demoEmail = "demo@assinahub.com"
    private static let demoPassword = "demo123"

    struct TokenResolution: Sendable {
        let token: String
        let isDemoFallback: Bool
    }

    private let apiClient: APIClient
    private let baseURL: URL
    private let tokenProvider: @MainActor @Sendable () -> String?

    private var cachedDemoToken: String?
    private var inFlightDemoLogin: Task<String, Error>?

    init(
        apiClient: APIClient,
        baseURL: URL,
        tokenProvider: @escaping @MainActor @Sendable () -> String?
    ) {
        self.apiClient = apiClient
        self.baseURL = baseURL
        self.tokenProvider = tokenProvider
    }

    func resolveToken() async throws -> TokenResolution {
        if !AppConfiguration.useMockAPI,
           AppConfiguration.apiBaseURL.host == baseURL.host,
           let userToken = await tokenProvider(),
           !userToken.isEmpty,
           userToken != "mock-token" {
            return TokenResolution(token: userToken, isDemoFallback: false)
        }

        if let cachedDemoToken {
            return TokenResolution(token: cachedDemoToken, isDemoFallback: true)
        }

        let token = try await loginWithDemoAccount()
        return TokenResolution(token: token, isDemoFallback: true)
    }

    func invalidateDemoToken(matching token: String) {
        if cachedDemoToken == token {
            cachedDemoToken = nil
        }
    }

    private func loginWithDemoAccount() async throws -> String {
        if let inFlightDemoLogin {
            return try await inFlightDemoLogin.value
        }

        let task = Task<String, Error> {
            let response: AnalyticsLoginResponseDTO = try await apiClient.post(
                path: AnalyticsEndpoint.login,
                body: AnalyticsLoginRequestDTO(
                    email: Self.demoEmail,
                    password: Self.demoPassword
                )
            )
            return response.token
        }
        inFlightDemoLogin = task

        do {
            let token = try await task.value
            inFlightDemoLogin = nil
            cachedDemoToken = token
            return token
        } catch {
            inFlightDemoLogin = nil
            throw error
        }
    }
}

private nonisolated struct AnalyticsLoginRequestDTO: Encodable, Sendable {
    let email: String
    let password: String
}

private nonisolated struct AnalyticsLoginResponseDTO: Decodable, Sendable {
    let token: String
}

private nonisolated struct AnalyticsMonthlySpendingDTO: Decodable, Sendable {
    let month: Date
    let amount: Decimal

    @MainActor
    func toModel() -> MonthlySpending {
        // O backend gera buckets no 1º dia do mês às 00:00:00Z;
        // converte ano/mês UTC para o calendário local evitando recuo de fuso (ex.: UTC-3).
        var utcCalendar = Calendar(identifier: .gregorian)
        utcCalendar.timeZone = TimeZone(secondsFromGMT: 0) ?? .gmt
        let components = utcCalendar.dateComponents([.year, .month], from: month)
        let localMonth = Calendar.current.date(from: DateComponents(
            year: components.year,
            month: components.month,
            day: 1
        )) ?? month

        return MonthlySpending(
            month: localMonth,
            amount: amount
        )
    }
}

private nonisolated struct AnalyticsSubscriptionDTO: Decodable, Sendable {
    let id: UUID
    let name: String
    let planName: String
    let price: Decimal
    let dueDate: Date
    let category: String
    let brand: AnalyticsSubscriptionBrandDTO
    let isActive: Bool

    @MainActor
    func toModel() -> Subscription {
        Subscription(
            id: id,
            name: name,
            planName: planName,
            price: price,
            dueDate: dueDate,
            category: Category(rawValue: category) ?? .other,
            brand: brand.toModel(),
            isActive: isActive
        )
    }
}

private nonisolated struct AnalyticsSubscriptionBrandDTO: Decodable, Sendable {
    let type: String
    let symbol: String?
    let tintHex: UInt?

    func toModel() -> SubscriptionBrand {
        switch type.lowercased() {
        case "spotify":
            .spotify
        case "netflix":
            .netflix
        case "icloud":
            .icloud
        case "figma":
            .figma
        case "youtube":
            .youtube
        default:
            .generic(
                symbol: symbol ?? "creditcard.fill",
                tintHex: tintHex ?? 0x6366F1
            )
        }
    }
}

struct MockAnalyticsService: AnalyticsServicing {
    enum Mode: Sendable {
        case sample
        case empty
        case failure(String)
    }

    private let mode: Mode

    init(mode: Mode = .sample) {
        self.mode = mode
    }

    func fetchActiveSubscriptions() async throws -> [Subscription] {
        switch mode {
        case .sample:
            return MockSubscriptionService.sampleSubscriptions().filter(\.isActive)
        case .empty:
            return []
        case let .failure(message):
            throw MockError(message: message)
        }
    }

    func fetchSpendingHistory(months: Int) async throws -> [MonthlySpending] {
        switch mode {
        case .sample:
            return MockSubscriptionService.sampleSpendingHistory(months: months)
        case .empty:
            return []
        case let .failure(message):
            throw MockError(message: message)
        }
    }

    private struct MockError: LocalizedError {
        let message: String
        var errorDescription: String? { message }
    }
}

/// Adapta um `SubscriptionServicing` existente para `AnalyticsServicing` sem alterar `SubscriptionService.swift`.
struct SubscriptionAnalyticsBridge: AnalyticsServicing {
    private let subscriptionService: any SubscriptionServicing

    init(subscriptionService: any SubscriptionServicing) {
        self.subscriptionService = subscriptionService
    }

    func fetchActiveSubscriptions() async throws -> [Subscription] {
        let snapshot = try await subscriptionService.fetchHomeSnapshot()
        return snapshot.subscriptions.filter(\.isActive)
    }

    func fetchSpendingHistory(months: Int) async throws -> [MonthlySpending] {
        try await subscriptionService.fetchSpendingHistory(months: months)
    }
}
