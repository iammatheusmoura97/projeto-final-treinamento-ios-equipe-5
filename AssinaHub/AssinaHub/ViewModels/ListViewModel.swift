import Foundation
import Observation

@Observable
@MainActor
final class ListViewModel {

    var subscriptions: [Subscription] = []
    var searchText = ""
    var selectedStatus: SubscriptionStatus = .all
    var updatingSubscriptionIDs: Set<UUID> = []
    
    var isLoading = false
    var errorMessage: String?

    private let service: SubscriptionServicing

    init(service: SubscriptionServicing = MockSubscriptionService()) {
        self.service = service
    }

    var filteredSubscriptions: [Subscription] {

        let searched = searchText.isEmpty
            ? subscriptions
            : subscriptions.filter {
                $0.name.localizedCaseInsensitiveContains(searchText)
            }

        switch selectedStatus {
        
        case .all:
            return searched

        case .active:
            return searched.filter(\.isActive)

        case .paused:
            return searched.filter { !$0.isActive }
        }
    }

    var activeCount: Int {
        subscriptions.filter(\.isActive).count
    }

    var pausedCount: Int {
        subscriptions.filter { !$0.isActive }.count
    }

    func loadSubscriptions() async {
        
        guard !isLoading else { return }
        
        isLoading = true
        errorMessage = nil
        
        defer { isLoading = false}
        
        do {
            subscriptions = try await service.fetchSubscriptions()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    func toggleSubscription(_ subscription: Subscription) async {

        guard !updatingSubscriptionIDs.contains(subscription.id),
              let index = subscriptions.firstIndex(where: {
                  $0.id == subscription.id
              }) else {
            return
        }

        updatingSubscriptionIDs.insert(subscription.id)
        defer {
            updatingSubscriptionIDs.remove(subscription.id)
        }

        let newStatus = !subscriptions[index].isActive

        do {
            let updated = try await service.updateStatus(
                id: subscription.id,
                isActive: newStatus
            )

            if let updatedIndex = subscriptions.firstIndex(where: {
                $0.id == subscription.id
            }) {
                subscriptions[updatedIndex] = updated
            }

        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func deleteSubscription(_ subscription: Subscription) async {

        do {
            try await service.deleteSubscription(id: subscription.id)
            subscriptions.removeAll {
                $0.id == subscription.id
            }

        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    func updateSubscription(_ subscription: Subscription) async throws {

        let updated = try await service.updateSubscription(
            id: subscription.id,
            subscription: subscription
        )

        guard let index = subscriptions.firstIndex(
            where: { $0.id == updated.id }
        ) else {
            return
        }

        subscriptions[index] = updated
    }
}
