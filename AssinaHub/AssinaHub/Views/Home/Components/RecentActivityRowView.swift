import SwiftUI

struct RecentActivityRowView: View {
    @Environment(AppTheme.self) private var theme

    let item: RecentActivityItem

    var body: some View {
        HStack(spacing: 12) {
            SubscriptionBrandBadge(brand: item.brand, size: 40)

            VStack(alignment: .leading, spacing: 3) {
                Text(item.title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.primary)

                Text(item.subtitle)
                    .font(.caption)
                    .foregroundStyle(theme.homeSecondaryText)
                    .lineLimit(1)
            }

            Spacer(minLength: 8)

            VStack(alignment: .trailing, spacing: 3) {
                Text(item.amountText)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.primary)

                Text(item.dateText)
                    .font(.caption2)
                    .foregroundStyle(theme.homeSecondaryText)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(
            theme.homeCardBackground,
            in: RoundedRectangle(cornerRadius: 18, style: .continuous)
        )
        .overlay {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .strokeBorder(theme.homeCardBorder, lineWidth: 1)
        }
        .accessibilityElement(children: .combine)
    }
}

#Preview("Atividade Recente") {
    let theme = AppTheme.preview
    let item = RecentActivityItem(
        id: UUID(),
        title: "Netflix",
        subtitle: "Plano Premium • Renovado",
        brand: .netflix,
        amountText: AppFormatters.currency(59.90),
        dateText: AppFormatters.shortDate(.now)
    )

    RecentActivityRowView(item: item)
        .padding()
        .background(theme.homeBackgroundGradient)
        .environment(theme)
}
