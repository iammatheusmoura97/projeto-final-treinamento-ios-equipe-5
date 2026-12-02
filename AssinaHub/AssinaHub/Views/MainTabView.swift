import SwiftUI

struct MainTabView: View {
    @Environment(AppRouter.self) private var appRouter

    let authentication: any AuthenticationServicing
    let subscriptionService: any SubscriptionServicing
    let theme: AppTheme

    var body: some View {
        @Bindable var router = appRouter

        TabView(selection: $router.selectedTab) {
            ForEach(AppTab.allCases) { tab in
                Tab(tab.title, systemImage: tab.systemImage, value: tab) {
                    NavigationStack(path: router.binding(for: tab)) {
                        tabContent(for: tab)
                            .navigationDestination(for: AppRoute.self) { route in
                                destinationView(for: route)
                            }
                    }
                    .environment(router.router(for: tab))
                }
            }
        }
    }

    @ViewBuilder
    private func tabContent(for tab: AppTab) -> some View {
        switch tab {
        case .home:
            HomeView(
                subscriptionService: subscriptionService,
                authentication: authentication
            )
        case .subscriptions:
            ContentUnavailableView(
                "Em desenvolvimento",
                systemImage: AppTab.subscriptions.systemImage,
                description: Text("A listagem completa de assinaturas será adicionada em breve.")
            )
            .navigationTitle(AppTab.subscriptions.title)
            .appScreenBackground()
        case .dashboard:
            ContentUnavailableView(
                "Em desenvolvimento",
                systemImage: AppTab.dashboard.systemImage,
                description: Text("Os gráficos detalhados de gastos serão adicionados em breve.")
            )
            .navigationTitle(AppTab.dashboard.title)
            .appScreenBackground()
        case .settings:
            SettingsView(theme: theme)
        }
    }

    @ViewBuilder
    private func destinationView(for route: AppRoute) -> some View {
        switch route {
        case .profile:
            ProfileView(authentication: authentication)
        }
    }
}

#Preview("Main Tabs") {
    let authentication = AuthenticationService.preview(authenticated: true)
    let theme = AppTheme.preview
    let router = AppRouter()

    MainTabView(
        authentication: authentication,
        subscriptionService: MockSubscriptionService(),
        theme: theme
    )
    .environment(authentication)
    .environment(theme)
    .environment(router)
}
