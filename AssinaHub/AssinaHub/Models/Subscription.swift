import Foundation

enum SubscriptionCategory: String, CaseIterable, Identifiable, Hashable, Sendable {
    case entertainment
    case productivity
    case other

    var id: String { rawValue }

    var title: String {
        switch self {
        case .entertainment: "Entretenimento"
        case .productivity: "Produtividade"
        case .other: "Outros"
        }
    }
}

enum SpendingPeriod: String, CaseIterable, Identifiable, Hashable, Sendable {
    case thisMonth
    case lastThreeMonths
    case lastSixMonths
    case thisYear

    var id: String { rawValue }

    var title: String {
        switch self {
        case .thisMonth: "Este mês"
        case .lastThreeMonths: "3 meses"
        case .lastSixMonths: "6 meses"
        case .thisYear: "Este ano"
        }
    }

    var monthMultiplier: Decimal {
        switch self {
        case .thisMonth: 1
        case .lastThreeMonths: 3
        case .lastSixMonths: 6
        case .thisYear: 12
        }
    }
}

enum SubscriptionBrand: Hashable, Sendable {
    case spotify
    case netflix
    case icloud
    case figma
    case youtube
    case generic(symbol: String, tintHex: UInt)
}

struct Subscription: Identifiable, Hashable, Sendable {
    let id: UUID
    let name: String
    let planName: String
    let price: Decimal
    let dueDate: Date
    let category: Category
    let brand: SubscriptionBrand
    var isActive: Bool

    init(
        id: UUID = UUID(),
        name: String,
        planName: String,
        price: Decimal,
        dueDate: Date,
        category: Category,
        brand: SubscriptionBrand,
        isActive: Bool = true
    ) {
        self.id = id
        self.name = name
        self.planName = planName
        self.price = price
        self.dueDate = dueDate
        self.category = category
        self.brand = brand
        self.isActive = isActive
    }

    func daysUntilRenewal(
        from referenceDate: Date = .now,
        calendar: Calendar = .current
    ) -> Int {
        let start = calendar.startOfDay(for: referenceDate)
        let target = calendar.startOfDay(for: dueDate)
        let days = calendar.dateComponents([.day], from: start, to: target).day ?? 0
        return max(0, days)
    }
}



enum SpendingPeriod: String, CaseIterable, Identifiable, Hashable, Sendable {
    case thisMonth
    case lastThreeMonths
    case lastSixMonths
    case thisYear

    var id: String { rawValue }

    var title: String {
        switch self {
        case .thisMonth: "Este mês"
        case .lastThreeMonths: "3 meses"
        case .lastSixMonths: "6 meses"
        case .thisYear: "Este ano"
        }
    }

    var monthMultiplier: Decimal {
        switch self {
        case .thisMonth: 1
        case .lastThreeMonths: 3
        case .lastSixMonths: 6
        case .thisYear: 12
        }
    }
}

enum SubscriptionBrand: Hashable, Sendable {
    case spotify
    case netflix
    case icloud
    case figma
    case youtube
    case generic(symbol: String, tintHex: UInt)
}


struct RecentActivity: Identifiable, Hashable, Sendable {
    let id: UUID
    let title: String
    let subtitle: String
    let amount: Decimal
    let date: Date
    let brand: SubscriptionBrand

    init(
        id: UUID = UUID(),
        title: String,
        subtitle: String,
        amount: Decimal,
        date: Date,
        brand: SubscriptionBrand
    ) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.amount = amount
        self.date = date
        self.brand = brand
    }
}

struct SubscriptionReminder: Identifiable, Hashable, Sendable {
    let id: UUID
    let title: String
    let detail: String
    let daysRemaining: Int

    init(
        id: UUID = UUID(),
        title: String,
        detail: String,
        daysRemaining: Int
    ) {
        self.id = id
        self.title = title
        self.detail = detail
        self.daysRemaining = daysRemaining
    }
}
