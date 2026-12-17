import SwiftUI

struct CategorySpendingSectionView: View {
    var title: String = "Gastos por categoria"
    let categories: [CategorySpending]
    var isVisible: Bool = true
    var baseDelay: Double = 0.1

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.headline.weight(.semibold))
                .appearEffect(isVisible, delay: baseDelay)

            // As linhas entram uma depois da outra
            ForEach(Array(categories.enumerated()), id: \.element.id) { index, category in
                CategorySpendingRowView(item: category, isVisible: isVisible)
                    .appearEffect(isVisible, delay: baseDelay + 0.05 + Double(index) * 0.06)
            }
        }
    }
}

#Preview("Gastos por Categoria") {
    let theme = AppTheme.preview
    let categories = [
        CategorySpending(id: .entertainment, percentage: 55, amount: 106.70),
        CategorySpending(id: .productivity, percentage: 29, amount: 55.00),
        CategorySpending(id: .other, percentage: 16, amount: 29.90)
    ]

    CategorySpendingSectionView(categories: categories)
        .padding()
        .background(theme.homeBackgroundGradient)
        .environment(theme)
}
