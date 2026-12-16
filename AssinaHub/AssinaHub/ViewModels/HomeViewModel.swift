import Foundation
import Observation

struct UpcomingRenewalItem: Identifiable, Hashable, Sendable {
    let id: UUID
    let subscription: Subscription
    let name: String
    let planName: String
    let brand: SubscriptionBrand
    let priceText: String
    let dueDateText: String
    let countdownText: String
}

struct RecentActivityItem: Identifiable, Hashable, Sendable {
    let id: UUID
    let title: String
    let subtitle: String
    let brand: SubscriptionBrand
    let amountText: String
    let dateText: String
}

@MainActor
@Observable
final class HomeViewModel {
    private let subscriptionService: any SubscriptionServicing
    private let authentication: any AuthenticationServicing

    var selectedPeriod: SpendingPeriod = .thisMonth {
        didSet { recomputeBreakdowns() }
    }

    var selectedCategory: Category?

    private(set) var loadState: LoadState = .idle
    private(set) var subscriptions: [Subscription] = []
    private(set) var monthlySavings: Decimal = 0

    // Estados derivados pré-calculados para evitar trabalho pesado durante o body.
    private(set) var activeCount: Int = 0
    private(set) var dueSoonCount: Int = 0
    private(set) var totalMonthlySpending: Decimal = 0
    private(set) var totalMonthlySpendingText: String = AppFormatters.currency(0)
    private(set) var monthlySavingsText: String = AppFormatters.currency(0)
    private(set) var upcomingRenewals: [UpcomingRenewalItem] = []
    private(set) var recentActivities: [RecentActivityItem] = []
    private(set) var categoryBreakdowns: [CategorySpending] = []
    private(set) var periodTotalSpendingText: String = AppFormatters.currency(0)
    private(set) var reminders: [SubscriptionReminder] = []
    
 

    init(
        subscriptionService: any SubscriptionServicing,
        authentication: any AuthenticationServicing
    ) {
        self.subscriptionService = subscriptionService
        self.authentication = authentication
    }

    var userAvatarURL: URL? {
        authentication.currentUser?.profilePhoto
    }

    var chartCenterAmountText: String {
        if let selectedCategory,
           let breakdown = categoryBreakdowns.first(where: { $0.category == selectedCategory }) {
            return AppFormatters.currency(breakdown.amount)
        }
        return periodTotalSpendingText
    }

    var chartCenterSubtitle: String {
        selectedCategory?.title ?? "Total"
    }

    var shouldShowEmptyState: Bool {
        loadState == .loaded && subscriptions.isEmpty
    }
    
    func load(force: Bool = false) async {
        if !force, loadState == .loaded { return }
        if loadState != .loaded {
            loadState = .loading
        }

        do {
            async let snapshotTask = subscriptionService.fetchHomeSnapshot()
            async let remindersTask = subscriptionService.fetchReminders(days: 7)
            _ = try? await authentication.refreshCurrentUser()

            let (snapshot, fetchedReminders) = try await (snapshotTask, remindersTask)
            guard !Task.isCancelled else { return }

            subscriptions = snapshot.subscriptions
            monthlySavings = snapshot.monthlySavings
            recomputeAll(
                recentActivities: snapshot.recentActivities,
                fetchedReminders: fetchedReminders
            )
            loadState = .loaded
        } catch is CancellationError {
            return
        } catch {
            loadState = .failed(error.localizedDescription)
        }
    }

    func refreshReminders() async {
        do {
            let fetched = try await subscriptionService.fetchReminders(days: 7)
            guard !Task.isCancelled else { return }
            reminders = fetched
            dueSoonCount = fetched.count
        } catch {
            // Mantém os lembretes já carregados caso o refresh pontual falhe.
        }
    }

    func toggleCategorySelection(_ category: Category) {
        if selectedCategory == category {
            selectedCategory = nil
        } else {
            selectedCategory = category
        }
    }

    // MARK: - Derived Computations

    private func recomputeAll(
        recentActivities rawActivities: [RecentActivity],
        fetchedReminders: [SubscriptionReminder]
    ) {
        let referenceDate = Date.now
        let active = subscriptions.filter(\.isActive)
        let sortedByRenewal = active
            .map { (subscription: $0, days: $0.daysUntilRenewal(from: referenceDate)) }
            .sorted { $0.days < $1.days }

        activeCount = active.count
        reminders = fetchedReminders
        dueSoonCount = fetchedReminders.count
        totalMonthlySpending = active.reduce(Decimal.zero) { $0 + $1.price }
        totalMonthlySpendingText = AppFormatters.currency(totalMonthlySpending)
        monthlySavingsText = AppFormatters.currency(monthlySavings)

        upcomingRenewals = sortedByRenewal.map { entry in
            let subscription = entry.subscription
            let priceText = AppFormatters.currency(subscription.price)
            let dueDateText = AppFormatters.dueDateLabel(subscription.dueDate)
            let countdownText = AppFormatters.countdownLabel(days: entry.days)
            return UpcomingRenewalItem(
                id: subscription.id,
                subscription: subscription,
                name: subscription.name,
                planName: subscription.planName,
                brand: subscription.brand,
                priceText: priceText,
                dueDateText: dueDateText,
                countdownText: countdownText
            )
        }

        recentActivities = rawActivities.map { activity in
            RecentActivityItem(
                id: activity.id,
                title: activity.title,
                subtitle: activity.subtitle,
                brand: activity.brand,
                amountText: AppFormatters.currency(activity.amount),
                dateText: AppFormatters.shortDate(activity.date)
            )
        }

        recomputeBreakdowns()
    }

    private func recomputeBreakdowns() {
        let active = subscriptions.filter(\.isActive)
        let multiplier = selectedPeriod.monthMultiplier
        let total = totalMonthlySpending * multiplier
        periodTotalSpendingText = AppFormatters.currency(total)

        let totalDouble = NSDecimalNumber(decimal: total).doubleValue
        guard totalDouble > 0 else {
            categoryBreakdowns = Category.allCases.map {
                CategorySpending(id: $0, percentage: 0, amount: 0)
            }
            return
        }

        let rawAmounts: [(Category, Decimal)] = Category.allCases.map { category in
            let sum = active
                .filter { $0.category == category }
                .reduce(Decimal.zero) { $0 + $1.price } * multiplier
            return (category, sum)
        }

        var percentages = rawAmounts.map { _, amount in
            Int((NSDecimalNumber(decimal: amount).doubleValue / totalDouble * 100).rounded())
        }

        // Garante soma exata de 100% na legenda.
        let diff = 100 - percentages.reduce(0, +)
        if let maxIndex = percentages.indices.max(by: { percentages[$0] < percentages[$1] }) {
            percentages[maxIndex] += diff
        }

        categoryBreakdowns = zip(rawAmounts, percentages).map { entry, percentage in
            CategorySpending(id: entry.0, percentage: percentage, amount: entry.1)
        }
    }
}
