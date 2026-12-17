import Foundation
import Observation

@MainActor
@Observable
final class SettingsViewModel {
    private let theme: AppTheme

    init(theme: AppTheme) {
        self.theme = theme
    }

    var availableAppearances: [AppAppearance] {
        AppAppearance.allCases
    }

    var selectedAppearance: AppAppearance {
        get { theme.appearance }
        set { theme.appearance = newValue }
    }
}
