import SwiftUI

struct HomeSpendingHeroView: View {
    @Environment(AppTheme.self) private var theme

    let totalMonthlyText: String
    let activeCount: Int
    let savingsText: String
    let dueSoonCount: Int

    var body: some View {
        VStack(spacing: 20) {
            VStack(spacing: 6) {
                Text("Suas Assinaturas")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(theme.homeSecondaryText)

                Text(totalMonthlyText)
                    .font(.system(.largeTitle, design: .rounded, weight: .bold))
                    .foregroundStyle(.primary)
                    .contentTransition(.numericText())
                    .minimumScaleFactor(0.75)
                    .lineLimit(1)

                Text("Gasto Mensal Total")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(theme.homeSecondaryText)
            }
            .multilineTextAlignment(.center)
            .accessibilityElement(children: .combine)

            HStack(spacing: 8) {
                MetricPillView(
                    systemImage: "checkmark",
                    label: "Ativas",
                    value: activeCount == 1 ? "1 Ativa" : "\(activeCount) Ativas"
                )

                MetricPillView(
                    systemImage: "tray.and.arrow.down",
                    label: "Economia",
                    value: savingsText
                )

                MetricPillView(
                    systemImage: "calendar",
                    label: "Vencem (\(dueSoonCount))",
                    value: "Em breve"
                )
            }
        }
    }
}

private struct MetricPillView: View {
    @Environment(AppTheme.self) private var theme
    @ScaledMetric(relativeTo: .caption) private var badgeSize: CGFloat = 30

    let systemImage: String
    let label: String
    let value: String

    var body: some View {
        HStack(spacing: 7) {
            Image(systemName: systemImage)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.primary)
                .frame(width: badgeSize, height: badgeSize)
                .background(theme.homeIconBadgeBackground, in: Circle())
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 1) {
                Text(label)
                    .font(.caption2.weight(.medium))
                    .foregroundStyle(theme.homeSecondaryText)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)

                Text(value)
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.primary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
            }
        }
        .padding(.leading, 6)
        .padding(.trailing, 10)
        .padding(.vertical, 7)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(theme.homePillBackground, in: Capsule())
        .overlay {
            Capsule()
                .strokeBorder(theme.homeCardBorder, lineWidth: 1)
        }
        .accessibilityElement(children: .combine)
    }
}

#Preview("Hero") {
    let theme = AppTheme.preview
    HomeSpendingHeroView(
        totalMonthlyText: "R$ 191,60",
        activeCount: 5,
        savingsText: "R$ 60,00",
        dueSoonCount: 2
    )
    .padding()
    .background(theme.homeBackgroundGradient)
    .environment(theme)
}
