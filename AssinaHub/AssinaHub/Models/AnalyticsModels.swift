import Foundation

struct MonthlySpending: Identifiable, Hashable, Sendable {
    let month: Date
    let amount: Decimal

    var id: Date { month }

    /// Valor em Double para o Swift Charts e animações numéricas.
    var value: Double { NSDecimalNumber(decimal: amount).doubleValue }

    /// Nome curto do mês usado no eixo x do gráfico (ex.: "set").
    var label: String {
        month.formatted(.dateTime.month(.abbreviated).locale(AppFormatters.brazilianLocale))
            .replacingOccurrences(of: ".", with: "")
    }
}

struct SmartTip: Hashable, Sendable {
    let title: String
    let message: String
}

extension Category {
    var systemImage: String {
        switch self {
        case .entertainment: "popcorn"
        case .productivity: "briefcase"
        case .utilities: "book.and.wrench"
        case .other: "square.grid.2x2"
        }
    }
}
