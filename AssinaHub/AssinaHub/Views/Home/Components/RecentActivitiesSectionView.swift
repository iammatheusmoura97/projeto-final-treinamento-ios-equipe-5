import SwiftUI

struct RecentActivitiesSectionView: View {
    let items: [RecentActivityItem]
    let onSeeAll: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeaderView(
                title: "Recentes",
                actionTitle: "Ver tudo",
                onAction: onSeeAll
            )

            if items.isEmpty {
                ContentUnavailableView(
                    "Nenhuma atividade recente",
                    systemImage: "clock",
                    description: Text("As renovações concluídas aparecerão aqui.")
                )
            } else {
                LazyVStack(spacing: 10) {
                    ForEach(items) { item in
                        RecentActivityRowView(item: item)
                    }
                }
            }
        }
    }
}

#Preview("Recentes") {
    let theme = AppTheme.preview
    let items = MockSubscriptionService.sampleRecentActivities().map { activity in
        RecentActivityItem(
            id: activity.id,
            title: activity.title,
            subtitle: activity.subtitle,
            brand: activity.brand,
            amountText: AppFormatters.currency(activity.amount),
            dateText: AppFormatters.shortDate(activity.date)
        )
    }

    RecentActivitiesSectionView(items: items, onSeeAll: {})
        .padding()
        .background(theme.homeBackgroundGradient)
        .environment(theme)
}
