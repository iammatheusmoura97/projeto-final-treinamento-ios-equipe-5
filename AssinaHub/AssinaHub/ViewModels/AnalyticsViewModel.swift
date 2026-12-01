import Foundation
import Observation

@MainActor
@Observable
final class AnalyticsViewModel {
    private static let monthsInChart = 6

    // Replace with the API response when the subscriptions service exists.
    // All mocks use USD; currency conversion is not handled yet.
    private(set) var subscriptions: [MockSubscription]

    private(set) var monthlySpending: [MonthlySpending] = []
    private(set) var categories: [CategorySpending] = []
    private(set) var smartTip: SmartTip?

    var selectedMonth: String?

    init(subscriptions: [MockSubscription] = MockSubscription.mocks) {
        self.subscriptions = subscriptions
        recalculate()
    }

    var currency: String {
        subscriptions.first?.currency.rawValue ?? MockSubscription.Currency.usd.rawValue
    }

    var selectedSpending: MonthlySpending? {
        monthlySpending.first { $0.label == selectedMonth } ?? monthlySpending.last
    }

    /// Change of the selected month compared to the previous one (0.12 = 12%).
    var changeFromPreviousMonth: Double? {
        guard let selected = selectedSpending,
              let index = monthlySpending.firstIndex(of: selected),
              index > 0 else { return nil }
        let previous = monthlySpending[index - 1].amount
        guard previous > 0 else { return nil }
        return (selected.amount - previous) / previous
    }

    private func recalculate() {
        monthlySpending = makeMonthlySpending()
        categories = makeCategories()
        smartTip = makeSmartTip()
        selectedMonth = monthlySpending.last?.label
    }

    /// Monthly cost of the subscriptions that existed in each of the last months.
    private func makeMonthlySpending() -> [MonthlySpending] {
        let calendar = Calendar.current
        guard let currentMonth = calendar.dateInterval(of: .month, for: .now)?.start else { return [] }

        return (0..<Self.monthsInChart).reversed().compactMap { offset in
            guard let start = calendar.date(byAdding: .month, value: -offset, to: currentMonth),
                  let end = calendar.date(byAdding: .month, value: 1, to: start) else { return nil }

            let amount = subscriptions
                .filter { isActive($0, from: start, to: end) }
                .reduce(0) { $0 + $1.monthlyPrice }
            return MonthlySpending(month: start, amount: amount)
        }
    }

    private func isActive(_ subscription: MockSubscription, from start: Date, to end: Date) -> Bool {
        guard subscription.startDate < end else { return false }
        switch subscription.status {
        case .active:
            return true
        case .cancelled, .expired:
            // The API has no cancel date, so `updatedAt` marks when it stopped.
            let stoppedAt = subscription.updatedAt ?? subscription.renewalDate ?? subscription.startDate
            return stoppedAt >= start
        }
    }

    /// Current monthly cost per category, biggest first.
    private func makeCategories() -> [CategorySpending] {
        let active = subscriptions.filter { $0.status == .active }
        let total = active.reduce(0) { $0 + $1.monthlyPrice }
        guard total > 0 else { return [] }

        return Dictionary(grouping: active, by: \.category)
            .map { category, items in
                let amount = items.reduce(0) { $0 + $1.monthlyPrice }
                return CategorySpending(category: category, amount: amount, share: amount / total)
            }
            .sorted { $0.amount > $1.amount }
    }

    /// Points to the next active subscription to renew.
    private func makeSmartTip() -> SmartTip? {
        let next = subscriptions
            .filter { $0.status == .active }
            .compactMap { subscription in subscription.renewalDate.map { (subscription, $0) } }
            .filter { $0.1 >= .now }
            .min { $0.1 < $1.1 }
        guard let (subscription, renewalDate) = next else { return nil }

        let days = Calendar.current.dateComponents([.day], from: .now, to: renewalDate).day ?? 0
        let price = subscription.price.formatted(.currency(code: subscription.currency.rawValue))
        let when = days <= 0 ? "hoje" : days == 1 ? "amanhã" : "em \(days) dias"
        return SmartTip(
            title: "Dica inteligente",
            message: "\(subscription.name) renova \(when) por \(price). Cancele antes disso se não estiver usando."
        )
    }
}
