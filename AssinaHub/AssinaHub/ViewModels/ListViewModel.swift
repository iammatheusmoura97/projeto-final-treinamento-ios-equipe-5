import Foundation
import Observation

@Observable
@MainActor
final class ListViewModel {

    var subscriptions: [Subscription] = []

    private let service: SubscriptionServicing

    init(service: SubscriptionServicing = MockSubscriptionService()) {
        self.service = service
    }

    func loadSubscriptions() async {
        do {
            let snapshot = try await service.fetchHomeSnapshot()
            subscriptions = snapshot.subscriptions
        } catch {
            print(error.localizedDescription)
        }
    }
}
