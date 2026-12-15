import Foundation

struct HomeDashboardSnapshot: Sendable {
    let subscriptions: [Subscription]
    let recentActivities: [RecentActivity]
    let monthlySavings: Decimal
}

protocol SubscriptionServicing: Sendable {
    func fetchHomeSnapshot() async throws -> HomeDashboardSnapshot
    func fetchReminders(days: Int) async throws -> [SubscriptionReminder]
    /// Gasto mensal dos últimos `months` meses, do mais antigo para o mês atual.
    func fetchSpendingHistory(months: Int) async throws -> [MonthlySpending]
    func fetchSubscriptions() async throws -> [Subscription]
    func updateStatus(id: UUID, isActive: Bool) async throws -> Subscription
    func deleteSubscription(id: UUID) async throws
    func updateSubscription(id: UUID,subscription: Subscription) async throws -> Subscription
}

struct RemoteSubscriptionService: SubscriptionServicing {
    private let apiClient: APIClient
    private let tokenProvider: @MainActor @Sendable () -> String?

    init(
        apiClient: APIClient = APIClient(),
        tokenProvider: @escaping @MainActor @Sendable () -> String?
    ) {
        self.apiClient = apiClient
        self.tokenProvider = tokenProvider
    }

    func fetchHomeSnapshot() async throws -> HomeDashboardSnapshot {
        guard let token = tokenProvider() else {
            throw APIError.missingAccessToken
        }

        let dto: HomeDashboardSnapshotDTO = try await apiClient.get(
            path: "/api/dashboard/home",
            bearerToken: token
        )
        return dto.toModel()
    }

    func fetchReminders(days: Int) async throws -> [SubscriptionReminder] {
        guard let token = tokenProvider() else {
            throw APIError.missingAccessToken
        }

        let dtos: [SubscriptionReminderDTO] = try await apiClient.get(
            path: "/api/dashboard/reminders",
            queryItems: [URLQueryItem(name: "days", value: String(days))],
            bearerToken: token
        )
        return dtos.map { $0.toModel() }
    }

    func fetchSpendingHistory(months: Int) async throws -> [MonthlySpending] {
        guard let token = tokenProvider() else {
            throw APIError.missingAccessToken
        }

        let dtos: [MonthlySpendingDTO] = try await apiClient.get(
            path: "/api/dashboard/spending-history",
            queryItems: [URLQueryItem(name: "months", value: String(months))],
            bearerToken: token
        )
        return dtos.map { $0.toModel() }
    }
    
    func fetchSubscriptions() async throws -> [Subscription] {
        guard let token = tokenProvider() else {
            throw APIError.missingAccessToken
        }

        let dto: [SubscriptionDTO] = try await apiClient.get(
            path: "/api/subscriptions",
            bearerToken: token
        )
        return dto.map { $0.toModel() }
    }
    
    func updateStatus(id: UUID, isActive: Bool) async throws -> Subscription {

        guard let token = tokenProvider() else {
            throw APIError.missingAccessToken
        }
        
        let body = UpdateStatusDTO(isActive: isActive)

        let dto: SubscriptionDTO = try await apiClient.patch(
            path: "/api/subscriptions/\(id.uuidString.lowercased())",
            body: body,
            bearerToken: token
        )

        return dto.toModel()
    }
    
    func deleteSubscription(id: UUID) async throws {

        guard let token = tokenProvider() else {
            throw APIError.missingAccessToken
        }

        try await apiClient.delete(
            path: "/api/subscriptions/\(id.uuidString.lowercased())",
            bearerToken: token
        )
    }
    
    func updateSubscription(
        id: UUID,
        subscription: Subscription
    ) async throws -> Subscription {

        guard let token = tokenProvider() else {
            throw APIError.missingAccessToken
        }

        let body = UpdateSubscriptionDTO(
            name: subscription.name,
            planName: subscription.planName,
            price: subscription.price,
            dueDate: subscription.dueDate,
            category: subscription.category.rawValue,
            brand: subscription.brand.apiValue,
            billingCycle: subscription.billingCycle.rawValue,
            isActive: subscription.isActive
        )

        let dto: SubscriptionDTO = try await apiClient.put(
            path: "/api/subscriptions/\(id.uuidString)",
            body: body,
            bearerToken: token
        )

        return dto.toModel()
    }
}

private nonisolated struct MonthlySpendingDTO: Decodable, Sendable {
    let month: Date
    let amount: Decimal

    @MainActor
    func toModel() -> MonthlySpending {
        MonthlySpending(
            month: month,
            amount: amount
        )
    }
}

private nonisolated struct SubscriptionReminderDTO: Decodable, Sendable {
    let id: UUID
    let title: String
    let detail: String
    let daysRemaining: Int

    @MainActor
    func toModel() -> SubscriptionReminder {
        SubscriptionReminder(
            id: id,
            title: title,
            detail: detail,
            daysRemaining: daysRemaining
        )
    }
}

private nonisolated struct HomeDashboardSnapshotDTO: Decodable, Sendable {
    let subscriptions: [SubscriptionDTO]
    let recentActivities: [RecentActivityDTO]
    let monthlySavings: Decimal

    @MainActor
    func toModel() -> HomeDashboardSnapshot {
        HomeDashboardSnapshot(
            subscriptions: subscriptions.map { $0.toModel() },
            recentActivities: recentActivities.map { $0.toModel() },
            monthlySavings: monthlySavings
        )
    }
}

private nonisolated struct SubscriptionDTO: Decodable, Sendable {
    let id: UUID
    let name: String
    let planName: String
    let price: Decimal
    let dueDate: Date
    let category: String
    let brand: SubscriptionBrandDTO
    let billingCycle: String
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
            billingCycle: BillingCycle(rawValue: billingCycle) ?? .monthly,
            isActive: isActive
        )
    }
}

private nonisolated struct RecentActivityDTO: Decodable, Sendable {
    let id: UUID
    let title: String
    let subtitle: String
    let amount: Decimal
    let date: Date
    let brand: SubscriptionBrandDTO

    @MainActor
    func toModel() -> RecentActivity {
        RecentActivity(
            id: id,
            title: title,
            subtitle: subtitle,
            amount: amount,
            date: date,
            brand: brand.toModel()
        )
    }
}

private nonisolated struct SubscriptionBrandDTO: Decodable, Sendable {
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

private nonisolated struct UpdateStatusDTO: Encodable, Sendable {
    let isActive: Bool
}

private nonisolated struct UpdateSubscriptionDTO: Encodable, Sendable {

    let name: String
    let planName: String
    let price: Decimal
    let dueDate: Date
    let category: String
    let brand: String
    let billingCycle: String
    let isActive: Bool
}


struct MockSubscriptionService: SubscriptionServicing {
    enum Mode: Sendable {
        case sample
        case empty
        case failure(String)
    }

    private let mode: Mode

    init(mode: Mode = .sample) {
        self.mode = mode
    }

    func fetchHomeSnapshot() async throws -> HomeDashboardSnapshot {
        switch mode {
        case .sample:
            return HomeDashboardSnapshot(
                subscriptions: Self.sampleSubscriptions(),
                recentActivities: Self.sampleRecentActivities(),
                monthlySavings: 60.00
            )
        case .empty:
            return HomeDashboardSnapshot(
                subscriptions: [],
                recentActivities: [],
                monthlySavings: 0
            )
        case let .failure(message):
            throw MockServiceError(message: message)
        }
    }

    func fetchReminders(days: Int) async throws -> [SubscriptionReminder] {
        switch mode {
        case .sample:
            return Self.sampleSubscriptions()
                .filter(\.isActive)
                .map { (sub: $0, days: $0.daysUntilRenewal()) }
                .filter { $0.days <= days }
                .sorted { $0.days < $1.days }
                .map { entry in
                    SubscriptionReminder(
                        id: entry.sub.id,
                        title: "\(entry.sub.name) (\(entry.sub.planName))",
                        detail: AppFormatters.reminderDueDetail(price: entry.sub.price, days: entry.days),
                        daysRemaining: entry.days
                    )
                }
        case .empty:
            return []
        case let .failure(message):
            throw MockServiceError(message: message)
        }
    }

    
    func fetchSpendingHistory(months: Int) async throws -> [MonthlySpending] {
         switch mode {
         case .sample:
             return Self.sampleSpendingHistory(months: months)
         case .empty:
             return []
         case let .failure(message):
             throw MockServiceError(message: message)
         }
     }

     /// Histórico simulado: parte do total atual e varia de forma determinística nos meses anteriores.
     static func sampleSpendingHistory(
         months: Int,
         referenceDate: Date = .now,
         calendar: Calendar = .current
     ) -> [MonthlySpending] {
         let currentTotal = sampleSubscriptions(referenceDate: referenceDate, calendar: calendar)
             .filter(\.isActive)
             .reduce(Decimal.zero) { $0 + $1.price }
         let factors: [Decimal] = [0.72, 0.78, 0.86, 0.83, 0.91, 1.0]
         guard let currentMonth = calendar.dateInterval(of: .month, for: referenceDate)?.start,
               months > 0 else { return [] }

         return (0..<months).reversed().compactMap { offset in
             guard let month = calendar.date(byAdding: .month, value: -offset, to: currentMonth) else { return nil }
             let factorIndex = max(0, factors.count - 1 - offset)
             return MonthlySpending(month: month, amount: currentTotal * factors[factorIndex])
         }
     }
    
    
    static func sampleSubscriptions(
        referenceDate: Date = .now,
        calendar: Calendar = .current
    ) -> [Subscription] {
        func date(addingDays days: Int) -> Date {
            calendar.date(byAdding: .day, value: days, to: referenceDate) ?? referenceDate
        }

        return [
            Subscription(
                name: "Spotify",
                planName: "Individual",
                price: 21.90,
                dueDate: date(addingDays: 6),
                category: .entertainment,
                brand: .spotify
            ),
            Subscription(
                name: "Netflix",
                planName: "Premium",
                price: 59.90,
                dueDate: date(addingDays: 3),
                category: .entertainment,
                brand: .netflix
            ),
            Subscription(
                name: "YouTube",
                planName: "Premium",
                price: 24.90,
                dueDate: date(addingDays: 13),
                category: .entertainment,
                brand: .youtube
            ),
            Subscription(
                name: "Figma",
                planName: "Pro",
                price: 55.00,
                dueDate: date(addingDays: 17),
                category: .productivity,
                brand: .figma
            ),
            Subscription(
                name: "iCloud+",
                planName: "200 GB",
                price: 29.90,
                dueDate: date(addingDays: 20),
                category: .other,
                brand: .icloud
            )
        ]
    }

    static func sampleRecentActivities(
        referenceDate: Date = .now,
        calendar: Calendar = .current
    ) -> [RecentActivity] {
        func date(addingDays days: Int) -> Date {
            calendar.date(byAdding: .day, value: days, to: referenceDate) ?? referenceDate
        }

        return [
            RecentActivity(
                title: "Netflix",
                subtitle: "Plano Premium • Renovado",
                amount: 59.90,
                date: date(addingDays: -27),
                brand: .netflix
            ),
            RecentActivity(
                title: "Spotify",
                subtitle: "Plano Individual • Renovado",
                amount: 21.90,
                date: date(addingDays: -24),
                brand: .spotify
            ),
            RecentActivity(
                title: "Figma",
                subtitle: "Plano Pro • Renovado",
                amount: 55.00,
                date: date(addingDays: -13),
                brand: .figma
            )
        ]
    }
    
    func fetchSubscriptions() async throws -> [Subscription] {
        try await fetchHomeSnapshot().subscriptions
    }
    
    func updateStatus(id: UUID, isActive: Bool) async throws -> Subscription {

        var subscriptions = try await fetchSubscriptions()

        guard let index = subscriptions.firstIndex(where: { $0.id == id }) else {
            throw APIError.invalidResponse
        }

        subscriptions[index].isActive = isActive

        return subscriptions[index]
    }
    
    func deleteSubscription(id: UUID) async throws {
        /// Mock: não realiza exclusão persistente.
    }
    
    func updateSubscription(
        id: UUID,
        subscription: Subscription
    ) async throws -> Subscription {

        var subscriptions = try await fetchSubscriptions()

        guard let index = subscriptions.firstIndex(where: {
            $0.id == id
        }) else {
            throw APIError.invalidResponse
        }

        subscriptions[index] = subscription

        return subscriptions[index]
    }

    private struct MockServiceError: LocalizedError {
        let message: String
        var errorDescription: String? { message }
    }
}
