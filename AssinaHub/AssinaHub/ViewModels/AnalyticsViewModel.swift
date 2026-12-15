import Foundation
import Observation

@MainActor
@Observable
final class AnalyticsViewModel {
    private static let monthsInChart = 6

    private let analyticsService: any AnalyticsServicing

    private(set) var loadState: LoadState = .idle
    private(set) var monthlySpending: [MonthlySpending] = []
    private(set) var categories: [CategorySpending] = []
    private(set) var smartTip: SmartTip?

    var selectedMonth: String?

    init(analyticsService: any AnalyticsServicing) {
        self.analyticsService = analyticsService
    }

    convenience init() {
        self.init(analyticsService: AnalyticsService())
    }

    convenience init(subscriptionService: any SubscriptionServicing) {
        self.init(analyticsService: SubscriptionAnalyticsBridge(subscriptionService: subscriptionService))
    }

    var selectedSpending: MonthlySpending? {
        monthlySpending.first { $0.label == selectedMonth } ?? monthlySpending.last
    }

    /// Variação do mês selecionado em relação ao anterior (0.12 = 12%).
    var changeFromPreviousMonth: Double? {
        guard let selected = selectedSpending,
              let index = monthlySpending.firstIndex(of: selected),
              index > 0 else { return nil }
        let previous = monthlySpending[index - 1].value
        guard previous > 0 else { return nil }
        return (selected.value - previous) / previous
    }

    func load(force: Bool = false) async {
        if !force, loadState == .loaded { return }
        loadState = .loading

        do {
            async let active = analyticsService.fetchActiveSubscriptions()
            async let history = analyticsService.fetchSpendingHistory(months: Self.monthsInChart)
            let (loadedActive, loadedHistory) = try await (active, history)
            guard !Task.isCancelled else { return }

            let activeSubscriptions = loadedActive.filter(\.isActive)
            monthlySpending = loadedHistory
            categories = makeCategories(from: activeSubscriptions)
            smartTip = makeSmartTip(from: activeSubscriptions)
            selectedMonth = monthlySpending.last?.label
            loadState = .loaded
        } catch is CancellationError {
            return
        } catch {
            loadState = .failed(error.localizedDescription)
        }
    }

    /// Gasto mensal atual por categoria, maior primeiro.
    private func makeCategories(from active: [Subscription]) -> [CategorySpending] {
        let total = active.reduce(Decimal.zero) { $0 + $1.price }
        let totalDouble = NSDecimalNumber(decimal: total).doubleValue
        guard totalDouble > 0 else { return [] }

        let grouped = Dictionary(grouping: active, by: \.category)
            .map { category, items in
                (category: category, amount: items.reduce(Decimal.zero) { $0 + $1.price })
            }
            .sorted { $0.amount > $1.amount }

        var percentages = grouped.map { entry in
            Int((NSDecimalNumber(decimal: entry.amount).doubleValue / totalDouble * 100).rounded())
        }

        // Garante soma exata de 100% ajustando a maior fatia.
        let diff = 100 - percentages.reduce(0, +)
        if let maxIndex = percentages.indices.max(by: { percentages[$0] < percentages[$1] }) {
            percentages[maxIndex] += diff
        }

        return zip(grouped, percentages).map { entry, percentage in
            CategorySpending(id: entry.category, percentage: percentage, amount: entry.amount)
        }
    }

    /// Aponta a próxima assinatura ativa a renovar.
    private func makeSmartTip(from active: [Subscription]) -> SmartTip? {
        guard let next = active.min(by: { $0.dueDate < $1.dueDate }) else { return nil }

        let days = next.daysUntilRenewal()
        let when = switch days {
        case 0: "hoje"
        case 1: "amanhã"
        default: "em \(days) dias"
        }
        return SmartTip(
            title: "Dica inteligente",
            message: "\(next.name) renova \(when) por \(AppFormatters.currency(next.price)). Cancele antes disso se não estiver usando."
        )
    }
}
