import Observation
import SwiftUI

enum AppAppearance: String, CaseIterable, Identifiable, Sendable {
    case system
    case light
    case dark

    var id: String { rawValue }

    var title: String {
        switch self {
        case .system: "Sistema"
        case .light: "Claro"
        case .dark: "Escuro"
        }
    }

    var colorScheme: ColorScheme? {
        switch self {
        case .system: nil
        case .light: .light
        case .dark: .dark
        }
    }
}

@MainActor
@Observable
final class AppTheme {
    private static let appearanceKey = "appAppearance"

    private let userDefaults: UserDefaults

    var appearance: AppAppearance {
        didSet {
            userDefaults.set(appearance.rawValue, forKey: Self.appearanceKey)
        }
    }

    init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
        if let rawValue = userDefaults.string(forKey: Self.appearanceKey),
           let stored = AppAppearance(rawValue: rawValue) {
            self.appearance = stored
        } else {
            self.appearance = .system
        }
    }

    // MARK: - Semantic Surfaces & Layout

    let cornerRadius: CGFloat = 20

    let background = Color("AppBackground")
    let surface = Color("AppSurface")

    // MARK: - Home Palette (Adaptive Light / Dark via Asset Catalog)

    let homeBackgroundTop = Color("HomeBackgroundTop")
    let homeBackgroundMiddle = Color("HomeBackgroundMiddle")
    let homeBackgroundBottom = Color("HomeBackgroundBottom")

    var homeBackgroundGradient: LinearGradient {
        LinearGradient(
            colors: [homeBackgroundTop, homeBackgroundMiddle, homeBackgroundBottom],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    let homeCardBackground = Color("HomeCardBackground")
    let homePillBackground = Color("HomePillBackground")
    let homeIconBadgeBackground = Color("HomeIconBadgeBackground")
    let homeCardBorder = Color("HomeCardBorder")
    let homeSecondaryText = Color("HomeSecondaryText")
    let homeDivider = Color("HomeDivider")

    // MARK: - Chart Palette

    let chartEntertainment = Color(red: 0.16, green: 0.33, blue: 0.63)
    let chartProductivity = Color(red: 0.87, green: 0.23, blue: 0.24)
    let chartUtilities = Color(red: 0.20, green: 0.65, blue: 0.35)
    let chartOther = Color("ChartOther")

    static var preview: AppTheme {
        let suiteName = "AssinaHub.PreviewTheme"
        let defaults = UserDefaults(suiteName: suiteName) ?? .standard
        return AppTheme(userDefaults: defaults)
    }
}

private struct AppScreenBackgroundModifier: ViewModifier {
    @Environment(AppTheme.self) private var theme

    func body(content: Content) -> some View {
        content
            .scrollContentBackground(.hidden)
            .background {
                theme.homeBackgroundGradient.ignoresSafeArea()
            }
    }
}

extension View {
    func appScreenBackground() -> some View {
        modifier(AppScreenBackgroundModifier())
    }
}
