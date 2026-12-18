import SwiftUI

struct HomeView: View {
    private let horizontalPadding: CGFloat = 18
    private let cardSpacing: CGFloat = 10

    @Environment(AppTheme.self) private var theme
    @Environment(AppRouter.self) private var appRouter
    @Environment(RouterPath.self) private var tabRouter

    @State private var viewModel: HomeViewModel

    init(
        subscriptionService: any SubscriptionServicing,
        authentication: any AuthenticationServicing
    ) {
        _viewModel = State(
            initialValue: HomeViewModel(
                subscriptionService: subscriptionService,
                authentication: authentication
            )
        )
    }

    var body: some View {
        @Bindable var router = tabRouter

        Group {
            switch viewModel.loadState {
            case .idle, .loading:
                ProgressView("Carregando assinaturas…")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            case let .failed(message):
                ContentUnavailableView {
                    Label("Não foi possível carregar", systemImage: "exclamationmark.triangle")
                } description: {
                    Text(message)
                } actions: {
                    Button("Tentar novamente") {
                        Task { await viewModel.load(force: true) }
                    }
                    .buttonStyle(.borderedProminent)
                }
            case .loaded:
                if viewModel.subscriptions.isEmpty {
                    emptyContent
                } else {
                    loadedContent
                }
            }
        }
        .appScreenBackground()
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                HomeBrandHeaderView()
            }
            .sharedBackgroundVisibility(.hidden)

            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    tabRouter.present(.reminders)
                } label: {
                    Label("Lembretes", systemImage: "bell")
                        .labelStyle(.iconOnly)
                }
            }

            ToolbarSpacer(.fixed, placement: .topBarTrailing)

            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    tabRouter.navigate(to: .profile)
                } label: {
                    ProfileAvatarView(
                        url: viewModel.userAvatarURL,
                        size: 36
                    )
                }
                .accessibilityLabel("Meu perfil")
            }
            .sharedBackgroundVisibility(.hidden)
        }
        .sheet(item: $router.presentedSheet) { destination in
            switch destination {
            case .reminders:
                RemindersSheetView(reminders: viewModel.reminders)
                    .task {
                        await viewModel.refreshReminders()
                    }
            }
        }
        .task {
            await viewModel.load()
        }
    }
    
    private var emptyContent: some View {
        ContentUnavailableView {
            Label("Nenhuma assinatura cadastrada", systemImage: "creditcard")
        } description: {
            Text("Cadastre uma assinatura para acompanhar seus gastos.")
        } actions: {
            Button("Ver assinaturas") {
                appRouter.selectedTab = .subscriptions
            }
            .buttonStyle(.borderedProminent)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(.horizontal, 24)
    }

    private var loadedContent: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 24) {
                HomeSpendingHeroView(
                    totalMonthlyText: viewModel.totalMonthlySpendingText,
                    activeCount: viewModel.activeCount,
                    savingsText: viewModel.monthlySavingsText,
                    dueSoonCount: viewModel.dueSoonCount
                )
                .padding(.top, 8)
                .padding(.horizontal, horizontalPadding)

                UpcomingRenewalsSectionView(
                    items: viewModel.upcomingRenewals,
                    horizontalPadding: horizontalPadding,
                    cardSpacing: cardSpacing,
                    onSeeAll: { appRouter.selectedTab = .subscriptions }
                )

                SpendingBreakdownCardView(
                    selectedPeriod: $viewModel.selectedPeriod,
                    breakdowns: viewModel.categoryBreakdowns,
                    centerAmountText: viewModel.chartCenterAmountText,
                    centerSubtitle: viewModel.chartCenterSubtitle,
                    selectedCategory: viewModel.selectedCategory,
                    onSelectCategory: { category in
                        viewModel.toggleCategorySelection(category)
                    }
                )
                .padding(.horizontal, horizontalPadding)

                RecentActivitiesSectionView(
                    items: viewModel.recentActivities,
                    onSeeAll: { appRouter.selectedTab = .dashboard }
                )
                .padding(.horizontal, horizontalPadding)
            }
            .padding(.bottom, 32)
        }
        .refreshable {
            await viewModel.load(force: true)
        }
    }
}

#Preview("Carregado") {
    let authentication = AuthenticationService.preview(authenticated: true)
    let theme = AppTheme.preview
    let appRouter = AppRouter()

    NavigationStack {
        HomeView(
            subscriptionService: MockSubscriptionService(mode: .sample),
            authentication: authentication
        )
    }
    .environment(authentication)
    .environment(theme)
    .environment(appRouter)
    .environment(appRouter.router(for: .home))
}

#Preview("Vazio") {
    let authentication = AuthenticationService.preview(authenticated: true)
    let theme = AppTheme.preview
    let appRouter = AppRouter()

    NavigationStack {
        HomeView(
            subscriptionService: MockSubscriptionService(mode: .empty),
            authentication: authentication
        )
    }
    .environment(authentication)
    .environment(theme)
    .environment(appRouter)
    .environment(appRouter.router(for: .home))
}

#Preview("Erro") {
    let authentication = AuthenticationService.preview(authenticated: true)
    let theme = AppTheme.preview
    let appRouter = AppRouter()

    NavigationStack {
        HomeView(
            subscriptionService: MockSubscriptionService(mode: .failure("Sem conexão com o servidor.")),
            authentication: authentication
        )
    }
    .environment(authentication)
    .environment(theme)
    .environment(appRouter)
    .environment(appRouter.router(for: .home))
}
