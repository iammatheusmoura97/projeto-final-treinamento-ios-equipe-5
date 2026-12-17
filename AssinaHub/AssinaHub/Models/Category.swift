import Foundation

enum Category: String, CaseIterable, Identifiable, Hashable, Sendable {
    case entertainment
    case productivity
    case utilities
    case other

    var id: String { rawValue }

    var title: String {
        switch self {
        case .entertainment: "Entretenimento"
        case .productivity: "Produtividade"
        case .utilities: "Utilidades"
        case .other: "Outros"
        }
    }
}

struct CategorySpending: Identifiable, Hashable, Sendable {
    let id: Category
    let percentage: Int
    let amount: Decimal

    var category: Category { id }
}
