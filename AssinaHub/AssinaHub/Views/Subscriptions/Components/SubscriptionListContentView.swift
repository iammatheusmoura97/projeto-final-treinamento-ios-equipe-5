import SwiftUI

struct SubscriptionListContentView: View {

    let subscriptions: [Subscription]
    let onToggle: (Subscription) -> Void
    let onSelect: (Subscription) -> Void
    let onDelete: (Subscription) -> Void

    var body: some View {

        LazyVStack(spacing: 16) {

            ForEach(subscriptions) { subscription in

                CardView(
                    subscription: subscription
                ) {
                    onToggle(subscription)
                }
                .onTapGesture {
                    onSelect(subscription)
                }
                .swipeActions {

                    Button(role: .destructive) {
                        onDelete(subscription)
                    } label: {
                        Label(
                            "Excluir",
                            systemImage: "trash"
                        )
                    }
                }
            }
        }
    }
}


