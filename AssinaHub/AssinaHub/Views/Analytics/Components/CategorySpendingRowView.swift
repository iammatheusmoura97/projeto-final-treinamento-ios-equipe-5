import SwiftUI

struct CategorySpendingRowView: View {
    private enum ColorSource {
        case fixed(Color)
        case category(SubscriptionCategory)
    }

    let title: String
    let subtitle: String
    let systemImage: String
    let percentage: Int
    var isVisible: Bool = true
    var ringAnimationDelay: Double = 0.3

    private let colorSource: ColorSource

    @Environment(AppTheme.self) private var theme

    init(
        title: String,
        subtitle: String,
        systemImage: String,
        color: Color,
        percentage: Int,
        isVisible: Bool = true,
        ringAnimationDelay: Double = 0.3
    ) {
        self.title = title
        self.subtitle = subtitle
        self.systemImage = systemImage
        self.colorSource = .fixed(color)
        self.percentage = percentage
        self.isVisible = isVisible
        self.ringAnimationDelay = ringAnimationDelay
    }

    init(
        item: CategorySpending,
        periodSuffix: String = "/mês",
        isVisible: Bool = true,
        ringAnimationDelay: Double = 0.3
    ) {
        self.title = item.category.title
        self.subtitle = "\(AppFormatters.currency(item.amount))\(periodSuffix)"
        self.systemImage = item.category.systemImage
        self.colorSource = .category(item.category)
        self.percentage = item.percentage
        self.isVisible = isVisible
        self.ringAnimationDelay = ringAnimationDelay
    }

    var body: some View {
        let resolvedColor: Color = switch colorSource {
        case let .fixed(color): color
        case let .category(category): category.chartColor(in: theme)
        }

        HStack(spacing: 16) {
            Image(systemName: systemImage)
                .font(.title3)
                .foregroundStyle(resolvedColor)
                .frame(width: 44, height: 44)
                .background(
                    theme.homeIconBadgeBackground,
                    in: RoundedRectangle(cornerRadius: 12, style: .continuous)
                )

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(theme.homeSecondaryText)
            }

            Spacer()

            ShareRingView(
                share: Double(percentage) / 100,
                color: resolvedColor,
                isVisible: isVisible,
                animationDelay: ringAnimationDelay
            )
        }
        .surfaceCard()
    }
}

#Preview("Linha de Categoria") {
    let theme = AppTheme.preview

    CategorySpendingRowView(
        item: CategorySpending(id: .entertainment, percentage: 55, amount: 106.70)
    )
    .padding()
    .background(theme.homeBackgroundGradient)
    .environment(theme)
}
