import Foundation

struct HomeDashboardSnapshot: Sendable {
    let subscriptions: [Subscription]
    let recentActivities: [RecentActivity]
    let monthlySavings: Decimal
}

protocol SubscriptionServicing: Sendable {
    func fetchHomeSnapshot() async throws -> HomeDashboardSnapshot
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

    private struct MockServiceError: LocalizedError {
        let message: String
        var errorDescription: String? { message }
    }
}
