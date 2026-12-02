import SwiftUI

struct UpcomingRenewalsSectionView: View {
    let items: [UpcomingRenewalItem]
    let horizontalPadding: CGFloat
    let cardSpacing: CGFloat
    let onSeeAll: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionHeaderView(
                title: "Próximas Renovações",
                actionTitle: "Ver tudo",
                onAction: onSeeAll
            )
            .padding(.horizontal, horizontalPadding)

            if items.isEmpty {
                ContentUnavailableView(
                    "Sem renovações próximas",
                    systemImage: "calendar.badge.checkmark",
                    description: Text("Suas próximas cobranças aparecerão aqui.")
                )
                .padding(.horizontal, horizontalPadding)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    LazyHStack(spacing: cardSpacing) {
                        ForEach(items) { item in
                            UpcomingRenewalCardView(item: item)
                                .containerRelativeFrame(
                                    .horizontal,
                                    count: 2,
                                    spacing: cardSpacing
                                )
                        }
                    }
                    .scrollTargetLayout()
                }
                .contentMargins(.horizontal, horizontalPadding, for: .scrollContent)
                .scrollTargetBehavior(.viewAligned)
            }
        }
    }
}

#Preview("Renovações") {
    let theme = AppTheme.preview
    let items = MockSubscriptionService.sampleSubscriptions().map { subscription in
        UpcomingRenewalItem(
            id: subscription.id,
            subscription: subscription,
            name: subscription.name,
            planName: subscription.planName,
            brand: subscription.brand,
            priceText: AppFormatters.currency(subscription.price),
            dueDateText: AppFormatters.dueDateLabel(subscription.dueDate),
            countdownText: AppFormatters.countdownLabel(days: subscription.daysUntilRenewal()),
            accessibilityLabel: subscription.name
        )
    }

    UpcomingRenewalsSectionView(
        items: items,
        horizontalPadding: 18,
        cardSpacing: 10,
        onSeeAll: {}
    )
    .padding(.vertical)
    .background(theme.homeBackgroundGradient)
    .environment(theme)
}
