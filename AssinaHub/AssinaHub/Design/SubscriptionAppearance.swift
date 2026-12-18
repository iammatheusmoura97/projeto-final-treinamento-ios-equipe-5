import SwiftUI

extension Category {
    func chartColor(in theme: AppTheme) -> Color {
        switch self {
        case .entertainment: theme.chartEntertainment
        case .productivity: theme.chartProductivity
        case .utilities: theme.chartUtilities
        case .other: theme.chartOther
        }
    }
}

extension SubscriptionBrand {
    var apiValue: String {
            switch self {
            case .spotify: "spotify"
            case .netflix: "netflix"
            case .icloud: "icloud"
            case .figma: "figma"
            case .youtube: "youtube"
            case .disney: "disney"
            case .adobe: "adobe"
            case .max: "max"
            case .adguard: "adguard"
            case .generic: "generic"
            }
        }
    
    func toBrand(name: String) -> Brand {
        switch self {

        case .spotify:
            Brand(
                name: name,
                iconName: "spotify-logo",
                color: "#1DB954",
                type: "spotify"
            )

        case .netflix:
            Brand(
                name: name,
                iconName: "netflix-logo",
                color: "#E50914",
                type: "netflix"
            )

        case .icloud:
            Brand(
                name: name,
                iconName: "icloud-logo",
                color: "#007AFF",
                type: "icloud"
            )

        case .figma:
            Brand(
                name: name,
                iconName: "figma-logo",
                color: "#A259FF",
                type: "figma"
            )

        case .youtube:
            Brand(
                name: name,
                iconName: "youtube-logo",
                color: "#FF0000",
                type: "youtube"
            )
            
        case .disney:
            Brand(
                name: name,
                iconName: "disney-logo",
                color: "#1359D9",
                type: "disney"
            )

        case .adobe:
            Brand(
                name: name,
                iconName: "adobe-logo",
                color: "#EB1F26",
                type: "adobe"
            )

        case .max:
            Brand(
                name: name,
                iconName: "max-logo",
                color: "#5933BF",
                type: "max"
            )

        case .adguard:
            Brand(
                name: name,
                iconName: "adguard-logo",
                color: "#40A659",
                type: "adguard"
            )

        case .generic(let symbol, let tintHex):
            Brand(
                name: name,
                iconName: "",
                color: String(format: "#%06X", tintHex),
                type: "generic",
                symbol: symbol
            )
        }
    }
    
    var symbolName: String {
        switch self {
        case .spotify: "music.note"
        case .netflix: "play.tv.fill"
        case .icloud: "icloud.fill"
        case .figma: "paintpalette.fill"
        case .youtube: "play.rectangle.fill"
        case .disney: "play.rectangle.fill"
        case .adobe: "paintbrush.fill"
        case .max: "play.tv.fill"
        case .adguard: "shield.fill"
        case let .generic(symbol, _): symbol
        }
    }

    var monogram: String? {
        switch self {
        case .netflix: "N"
        default: nil
        }
    }

    func foregroundColor(in theme: AppTheme) -> Color {
        switch self {
        case .spotify:
            Color(red: 0.11, green: 0.72, blue: 0.33)
        case .netflix:
            Color(red: 0.85, green: 0.08, blue: 0.12)
        case .icloud:
            Color(red: 0.14, green: 0.52, blue: 0.96)
        case .figma:
            Color(red: 0.56, green: 0.27, blue: 0.96)
        case .youtube:
            Color(red: 0.92, green: 0.16, blue: 0.16)
        case .disney:
            Color(red: 0.07, green: 0.35, blue: 0.85)
        case .adobe:
            Color(red: 0.92, green: 0.12, blue: 0.15)
        case .max:
            Color(red: 0.35, green: 0.20, blue: 0.75)
        case .adguard:
            Color(red: 0.25, green: 0.65, blue: 0.35)
        case let .generic(_, tintHex):
            Color(hex: tintHex) ?? theme.chartEntertainment
        }
    }

    func badgeBackgroundColor(in theme: AppTheme) -> Color {
        foregroundColor(in: theme).opacity(0.16)
    }
}

private extension Color {
    init?(hex: UInt) {
        guard hex <= 0xFFFFFF else { return nil }
        let red = Double((hex >> 16) & 0xFF) / 255.0
        let green = Double((hex >> 8) & 0xFF) / 255.0
        let blue = Double(hex & 0xFF) / 255.0
        self.init(red: red, green: green, blue: blue)
    }
}
