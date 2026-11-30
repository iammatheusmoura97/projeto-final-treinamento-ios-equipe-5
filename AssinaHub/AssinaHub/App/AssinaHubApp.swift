import SwiftUI

@main
struct AssinaHubApp: App {
    @State private var authentication = AuthenticationService()
    @AppStorage(AppTheme.appearanceKey)
    private var appearance: AppAppearance = .system

    var body: some Scene {
        WindowGroup {
            Group {
                if authentication.isAuthenticated {
                    HomeView()
                } else {
                    LoginView()
                }
            }
            .environment(authentication)
            .preferredColorScheme(appearance.colorScheme)
        }
    }
}
