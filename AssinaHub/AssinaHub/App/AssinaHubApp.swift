import SwiftUI

@main
@MainActor
struct AssinaHubApp: App {
    @State private var authentication: AuthenticationService
    @State private var theme = AppTheme()
    @State private var router = AppRouter()

    private let subscriptionService: any SubscriptionServicing

    init() {
        let apiClient = APIClient(baseURL: AppConfiguration.apiBaseURL)
        let authService = AuthenticationService(
            apiClient: apiClient,
            useMockAPI: AppConfiguration.useMockAPI
        )
        _authentication = State(initialValue: authService)

        if AppConfiguration.useMockAPI {
            subscriptionService = MockSubscriptionService()
        } else {
            subscriptionService = RemoteSubscriptionService(
                apiClient: apiClient,
                tokenProvider: { [weak authService] in authService?.accessToken }
            )
        }
    }

    var body: some Scene {
        WindowGroup {
            Group {
                if authentication.isAuthenticated {
                    MainTabView(
                        authentication: authentication,
                        subscriptionService: subscriptionService,
                        theme: theme
                    )
                } else {
                    LoginView(authentication: authentication)
                }
            }
            .environment(authentication)
            .environment(theme)
            .environment(router)
            .preferredColorScheme(theme.appearance.colorScheme)
            .onChange(of: authentication.isAuthenticated) { _, isAuthenticated in
                if !isAuthenticated {
                    router.resetAll()
                }
            }
        }
    }
}
