import SwiftUI

struct ListView: View {

    @Environment(AppTheme.self) private var theme

    @State private var viewModel = ListViewModel()
    @State private var selectedSubscription: Subscription?

    var body: some View {

        ScrollView {

            VStack(alignment: .leading, spacing: 24) {

                    SubscriptionHeaderView(
                        totalSubscriptions: viewModel.subscriptions.count
                    )

                    SubscriptionSearchBarView(
                        searchText: $viewModel.searchText
                    )

                    SubscriptionFilterBarView(
                        selectedStatus: $viewModel.selectedStatus,
                        totalCount: viewModel.subscriptions.count,
                        activeCount: viewModel.activeCount,
                        pausedCount: viewModel.pausedCount
                    )

                    if viewModel.subscriptions.isEmpty {

                        EmptySubscriptionsView()

                    } else if viewModel.filteredSubscriptions.isEmpty {

                        NoResultsView()

                    } else {

                        SubscriptionListContentView(
                            subscriptions: viewModel.filteredSubscriptions,
                            onToggle: viewModel.toggleSubscription,
                            onSelect: {
                                selectedSubscription = $0
                            },
                            onDelete: viewModel.deleteSubscription
                        )
                    }
                }
                .padding()
        }
        .appScreenBackground()
        .sheet(item: $selectedSubscription) { subscription in

            DetailView(
                subscription: subscription
            )
        }
        .task {
            await viewModel.loadSubscriptions()
        }
    }
}
