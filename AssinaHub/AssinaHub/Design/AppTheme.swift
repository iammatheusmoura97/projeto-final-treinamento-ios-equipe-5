import SwiftUI
import UIKit

enum AppAppearance: String, CaseIterable {
    case system, light, dark

    var title: String {
        switch self {
        case .system: return "Sistema"
        case .light: return "Claro"
        case .dark: return "Escuro"
        }
    }

    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }
}


// Trocar as cores quando tivermos um design pra seguir
enum AppTheme {
    static let appearanceKey = "appAppearance"
    static let background = Color(uiColor: .systemGroupedBackground)
    static let surface = Color(uiColor: .secondarySystemGroupedBackground)
    static let cornerRadius: CGFloat = 20

    static let summaryGradient = LinearGradient(
        colors: [
            Color(red: 0.13, green: 0.22, blue: 0.55),
            Color(red: 0.20, green: 0.18, blue: 0.47)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}
