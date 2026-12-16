import Foundation

protocol AnalyticsServicing: Sendable {
    /// Assinaturas ativas usadas no cálculo de categorias e dica inteligente.
    func fetchActiveSubscriptions() async throws -> [Subscription]
    /// Gasto mensal dos últimos `months` meses, do mais antigo para o mês atual.
    func fetchSpendingHistory(months: Int) async throws -> [MonthlySpending]
}

/// Decide quando a tela de Analytics deve recorrer aos dados de mock.
nonisolated enum AnalyticsFallbackPolicy {
    /// `true` somente quando o servidor respondeu com erro HTTP 5xx (ex.: 500, 503).
    /// Falha de rede, 401, 404, 400 ou erro de decodificação não disparam o mock.
    static func shouldUseMock(for error: Error) -> Bool {
        guard case let APIError.serverError(statusCode, _) = error else { return false }
        return (500...599).contains(statusCode)
    }

    static func noticeMessage(for error: Error) -> String {
        if case let APIError.serverError(statusCode, _) = error {
            return "O servidor retornou um erro interno (HTTP \(statusCode)). Exibindo dados de demonstração (mock)."
        }
        return "Exibindo dados de demonstração (mock)."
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
