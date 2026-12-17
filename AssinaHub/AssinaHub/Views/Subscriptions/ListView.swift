import SwiftUI

struct ListView: View {

    @Environment(AppTheme.self) private var theme

    @State private var viewModel = ListViewModel()
    @State private var selectedSubscription: Subscription?
    
    private let subscriptionService: any SubscriptionServicing
    
    init(service: any SubscriptionServicing) {
        self.subscriptionService = service
        _viewModel = State(initialValue: ListViewModel(service: service))
        }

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

                    if viewModel.isLoading && viewModel.subscriptions.isEmpty {
                        ProgressView("Carregando assinaturas...")
                            .frame(maxWidth: .infinity)
                            .padding()
                        
                    } else if let errorMessage = viewModel.errorMessage {
                        ContentUnavailableView {
                            Label (
                                "Não foi possível carregar",
                                systemImage: "wifi.exclamationmark"
                            )
                        } description: {
                            Text(errorMessage)
                        } actions: {
                            Button("Tentar novamente") {
                                Task {
                                    await viewModel.loadSubscriptions()
                                }
                            }
                        }
                    } else if viewModel.subscriptions.isEmpty {

                        EmptySubscriptionsView()

                    } else if viewModel.filteredSubscriptions.isEmpty {

                        NoResultsView()

                    } else {
                        
                        SubscriptionListContentView(
                            subscriptions: viewModel.filteredSubscriptions,
                            onToggle: { subscription in
                                Task {
                                    await viewModel.toggleSubscription(subscription)
                                }
                            },
                            onSelect: {
                                selectedSubscription = $0
                            },
                            onDelete: { subscription in
                                Task {
                                    await viewModel.deleteSubscription(subscription)
                                }
                            }
                        )
                    }
                }
                .padding()
            }
            .appScreenBackground()
            .sheet(item: $selectedSubscription) { subscription in
                DetailView(
                    subscription: subscription,
                    subscriptionService: subscriptionService,
                    onSaved: {
                        selectedSubscription = nil

                        Task {
                            await viewModel.loadSubscriptions()
                        }
                    }
                )
            }
        .task {
            await viewModel.loadSubscriptions()
        }
    }
}
