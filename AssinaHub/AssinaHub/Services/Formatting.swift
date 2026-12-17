import Foundation

enum AppFormatters {
    static let brazilianLocale = Locale(identifier: "pt_BR")

    static let brlCurrency: Decimal.FormatStyle.Currency = .currency(code: "BRL")
        .locale(brazilianLocale)

    static let shortDayMonth: Date.FormatStyle = Date.FormatStyle(locale: brazilianLocale)
        .day(.twoDigits)
        .month(.abbreviated)

    static func currency(_ amount: Decimal) -> String {
        amount.formatted(brlCurrency)
    }

    static func shortDate(_ date: Date) -> String {
        date.formatted(shortDayMonth)
            .replacingOccurrences(of: " de ", with: " ")
            .replacingOccurrences(of: ".", with: "")
    }

    static func dueDateLabel(_ date: Date) -> String {
        "Vence \(shortDate(date))"
    }

    static func countdownLabel(days: Int) -> String {
        switch days {
        case 0: "Hoje"
        case 1: "/1 dia"
        default: "/\(days) dias"
        }
    }

    static func reminderDueDetail(price: Decimal, days: Int) -> String {
        let formattedPrice = currency(price)
        let suffix: String = switch days {
        case 0: "Vence hoje"
        case 1: "Vence amanhã"
        case 2: "Vence depois de amanhã"
        default: "Vence em \(days) dias"
        }
        return "\(formattedPrice) • \(suffix)"
    }
}
