import Foundation
import Observation

@Observable
@MainActor
final class ListViewModel {

    var subscriptions: [Subscription] = []

    var searchText = ""

    var selectedStatus: SubscriptionStatus = .all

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
        
        guard subscriptions.isEmpty else {
                    return
                }
        
        do {
            let snapshot = try await service.fetchHomeSnapshot()
            subscriptions = snapshot.subscriptions
        } catch {
            print(error.localizedDescription)
        }
    }
    
    func toggleSubscription(_ subscription: Subscription) {

        guard let index = subscriptions.firstIndex(
            where: { $0.id == subscription.id }
        ) else {
            return
        }

        subscriptions[index].isActive.toggle()
    }
    
    func deleteSubscription(_ subscription: Subscription) {

        subscriptions.removeAll {
            $0.id == subscription.id
        }
    }
}
