import Foundation

// MARK: - Mock Subscription

/// Mock of the API's `Subscription` mongoose model, used until the API is ready.
struct MockSubscription: Identifiable, Codable, Hashable {
    let id: String
    var name: String
    var price: Double
    var currency: Currency
    var frequency: Frequency?
    var category: Category
    var paymentMethod: String
    var status: Status
    var startDate: Date
    var renewalDate: Date?
    var user: String
    var createdAt: Date?
    var updatedAt: Date?

    enum CodingKeys: String, CodingKey {
        case id = "_id"
        case name, price, currency, frequency, category, paymentMethod
        case status, startDate, renewalDate, user, createdAt, updatedAt
    }

    enum Currency: String, Codable, CaseIterable {
        case usd = "USD"
        case eur = "EUR"
        case gbp = "GBP"
    }

    enum Frequency: String, Codable, CaseIterable {
        case daily, weekly, monthly, yearly

        /// Same values the API uses to auto-calculate `renewalDate`.
        var renewalPeriodInDays: Int {
            switch self {
            case .daily: return 1
            case .weekly: return 7
            case .monthly: return 30
            case .yearly: return 365
            }
        }
    }

    enum Category: String, Codable, CaseIterable {
        case sports, news, entertainment, lifestyle, technology, finance, politics, other
    }

    enum Status: String, Codable, CaseIterable {
        case active, cancelled, expired
    }

    /// Price normalized to one month, used to compare subscriptions with different frequencies.
    var monthlyPrice: Double {
        switch frequency {
        case .daily: return price * 30
        case .weekly: return price * 52 / 12
        case .yearly: return price / 12
        case .monthly, nil: return price
        }
    }
}

extension MockSubscription {
    // Dates are relative to today so the analytics chart always shows the last months.
    static let mocks: [MockSubscription] = [
        .mock(id: "1", name: "Netflix", price: 22.99, frequency: .monthly, category: .entertainment, monthsAgo: 14),
        .mock(id: "2", name: "Spotify", price: 11.99, frequency: .monthly, category: .entertainment, monthsAgo: 30),
        .mock(id: "3", name: "Disney+", price: 139.99, frequency: .yearly, category: .entertainment, monthsAgo: 4),
        .mock(id: "4", name: "Notion", price: 10.00, frequency: .monthly, category: .technology, monthsAgo: 8),
        .mock(id: "5", name: "iCloud+", price: 2.99, frequency: .monthly, category: .technology, monthsAgo: 24),
        .mock(id: "6", name: "ChatGPT Plus", price: 20.00, frequency: .monthly, category: .technology, monthsAgo: 2),
        .mock(id: "7", name: "The New York Times", price: 6.25, frequency: .weekly, category: .news, monthsAgo: 5),
        .mock(id: "8", name: "Strava", price: 79.99, frequency: .yearly, category: .sports, monthsAgo: 10),
        .mock(id: "9", name: "Headspace", price: 12.99, frequency: .monthly, category: .lifestyle, monthsAgo: 3, status: .cancelled),
        .mock(id: "10", name: "YNAB", price: 14.99, frequency: .monthly, category: .finance, monthsAgo: 1)
    ]

    private static func mock(
        id: String,
        name: String,
        price: Double,
        frequency: Frequency,
        category: Category,
        monthsAgo: Int,
        status: Status = .active
    ) -> MockSubscription {
        let calendar = Calendar.current
        let now = Date.now
        let startDate = calendar.date(byAdding: .month, value: -monthsAgo, to: now) ?? now

        // Next renewal after today, following the API's renewal periods
        var renewalDate = startDate
        while renewalDate <= now {
            renewalDate = calendar.date(byAdding: .day, value: frequency.renewalPeriodInDays, to: renewalDate) ?? now
        }

        return MockSubscription(
            id: id,
            name: name,
            price: price,
            currency: .usd,
            frequency: frequency,
            category: category,
            paymentMethod: "Credit Card",
            status: status,
            startDate: startDate,
            renewalDate: renewalDate,
            user: "mock-user-id",
            createdAt: startDate,
            updatedAt: startDate
        )
    }
}

// MARK: - Analytics values (derived from subscriptions)

struct MonthlySpending: Identifiable, Equatable {
    let month: Date
    let amount: Double

    var id: Date { month }

    /// Short month name used as the chart's x value (e.g. "Sep").
    var label: String { month.formatted(.dateTime.month(.abbreviated)) }
}

struct CategorySpending: Identifiable {
    let category: MockSubscription.Category
    let amount: Double
    let share: Double

    var id: MockSubscription.Category { category }
}

struct SmartTip {
    let title: String
    let message: String
}

extension MockSubscription.Category {
    var title: String {
        switch self {
        case .sports: return "Esportes"
        case .news: return "Notícias"
        case .entertainment: return "Entretenimento"
        case .lifestyle: return "Estilo de vida"
        case .technology: return "Tecnologia"
        case .finance: return "Finanças"
        case .politics: return "Política"
        case .other: return "Outros"
        }
    }

    var systemImage: String {
        switch self {
        case .sports: return "figure.run"
        case .news: return "newspaper"
        case .entertainment: return "popcorn"
        case .lifestyle: return "leaf"
        case .technology: return "laptopcomputer"
        case .finance: return "dollarsign.circle"
        case .politics: return "building.columns"
        case .other: return "square.grid.2x2"
        }
    }
}
