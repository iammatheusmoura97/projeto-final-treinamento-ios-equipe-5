import SwiftUI

struct UpcomingRenewalCardView: View {
    @Environment(AppTheme.self) private var theme

    let item: UpcomingRenewalItem

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(alignment: .top) {
                SubscriptionBrandBadge(brand: item.brand, size: 42)
                Spacer(minLength: 8)
                Text(item.planName)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.primary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(theme.homePillBackground, in: Capsule())
                    .overlay {
                        Capsule()
                            .strokeBorder(theme.homeCardBorder, lineWidth: 1)
                    }
            }

            HStack(alignment: .center, spacing: 8) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(item.name)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.primary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.85)

                    Text(item.dueDateText)
                        .font(.caption2)
                        .foregroundStyle(theme.homeSecondaryText)
                        .lineLimit(1)
                        .minimumScaleFactor(0.85)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                Divider()
                    .frame(height: 32)
                    .overlay(theme.homeDivider)
                    .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: 3) {
                    Text(item.priceText)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.primary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)

                    Text(item.countdownText)
                        .font(.caption2)
                        .foregroundStyle(theme.homeSecondaryText)
                        .lineLimit(1)
                }
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 14)
        .background(
            theme.homeCardBackground,
            in: RoundedRectangle(cornerRadius: 22, style: .continuous)
        )
        .overlay {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .strokeBorder(theme.homeCardBorder, lineWidth: 1)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(item.accessibilityLabel)
    }
}

#Preview("Card de Renovação") {
    let theme = AppTheme.preview
    let sample = Subscription(
        name: "Spotify",
        planName: "Individual",
        price: 21.90,
        dueDate: Calendar.current.date(byAdding: .day, value: 6, to: .now) ?? .now,
        category: .entertainment,
        brand: .spotify
    )
    let item = UpcomingRenewalItem(
        id: sample.id,
        subscription: sample,
        name: sample.name,
        planName: sample.planName,
        brand: sample.brand,
        priceText: AppFormatters.currency(sample.price),
        dueDateText: AppFormatters.dueDateLabel(sample.dueDate),
        countdownText: AppFormatters.countdownLabel(days: sample.daysUntilRenewal()),
        accessibilityLabel: "\(sample.name), plano \(sample.planName)"
    )

    UpcomingRenewalCardView(item: item)
        .frame(width: 190)
        .padding()
        .background(theme.homeBackgroundGradient)
        .environment(theme)
}
