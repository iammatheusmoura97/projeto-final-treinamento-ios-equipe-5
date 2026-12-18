import SwiftUI
import FirebaseCore
import GoogleSignIn

@main
@MainActor
struct AssinaHubApp: App {

    @State private var authentication: AuthenticationService
    @State private var theme = AppTheme()
    @State private var router = AppRouter()

    private let subscriptionService: any SubscriptionServicing

    init() {
        if FirebaseApp.app() == nil {
            FirebaseApp.configure()
        }

        let apiClient = APIClient(
            baseURL: AppConfiguration.apiBaseURL
        )

        let authService = AuthenticationService(
            apiClient: apiClient,
            useMockAPI: AppConfiguration.useMockAPI
        )

        _authentication = State(initialValue: authService)

//        if AppConfiguration.useMockAPI {
//            subscriptionService = MockSubscriptionService()
//        } else {
//            subscriptionService = RemoteSubscriptionService(
//                apiClient: apiClient,
//                tokenProvider: { [weak authService] in
//                    authService?.accessToken
//                }
//            )
//        }
        
        subscriptionService = RemoteSubscriptionService(
            apiClient: apiClient,
            tokenProvider: { [weak authService] in
                guard let authService else {
                    throw APIError.missingAccessToken
                }

                return try await authService.firebaseIDToken()
            }
        )
    }

    var body: some Scene {
        WindowGroup {
            appContent
                .environment(authentication)
                .environment(theme)
                .environment(router)
                .preferredColorScheme(theme.appearance.colorScheme)
                .onChange(of: authentication.isAuthenticated) {
                    _, isAuthenticated in

                    if !isAuthenticated {
                        router.resetAll()
                    }
                }
                .onOpenURL { url in
                    _ = GIDSignIn.sharedInstance.handle(url)
                }
        }
    }

    @ViewBuilder
    private var appContent: some View {
        if authentication.isAuthenticated {
            MainTabView(
                authentication: authentication,
                subscriptionService: subscriptionService,
                theme: theme
            )
        } else {
            NavigationStack {
                LoginView(authentication: authentication)
            }
        }
    }
}
