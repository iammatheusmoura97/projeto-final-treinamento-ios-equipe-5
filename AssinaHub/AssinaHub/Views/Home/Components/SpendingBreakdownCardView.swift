import Charts
import SwiftUI

struct SpendingBreakdownCardView: View {
    @Environment(AppTheme.self) private var theme

    @Binding var selectedPeriod: SpendingPeriod
    let breakdowns: [CategorySpending]
    let centerAmountText: String
    let centerSubtitle: String
    let selectedCategory: SubscriptionCategory?
    let onSelectCategory: (SubscriptionCategory) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            SpendingBreakdownHeaderView(selectedPeriod: $selectedPeriod)

            HStack(alignment: .center, spacing: 20) {
                SpendingDonutChartView(
                    breakdowns: breakdowns,
                    centerAmountText: centerAmountText,
                    centerSubtitle: centerSubtitle,
                    selectedCategory: selectedCategory
                )
                .frame(width: 162, height: 162)

                VStack(alignment: .leading, spacing: 14) {
                    ForEach(breakdowns) { item in
                        Button {
                            withAnimation(.snappy(duration: 0.25)) {
                                onSelectCategory(item.category)
                            }
                        } label: {
                            CategoryLegendRow(
                                item: item,
                                isDimmed: selectedCategory != nil && selectedCategory != item.category
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding(20)
        .background(
            theme.homeCardBackground,
            in: RoundedRectangle(cornerRadius: 26, style: .continuous)
        )
        .overlay {
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .strokeBorder(theme.homeCardBorder, lineWidth: 1)
        }
    }
}

private struct SpendingBreakdownHeaderView: View {
    @Environment(AppTheme.self) private var theme
    @Binding var selectedPeriod: SpendingPeriod

    var body: some View {
        HStack(spacing: 12) {
            Text("Para onde vai seu dinheiro")
                .font(.headline.weight(.semibold))
                .foregroundStyle(.primary)
                .lineLimit(1)
                .minimumScaleFactor(0.85)

            Spacer(minLength: 4)

            Menu {
                Picker("Período", selection: $selectedPeriod.animation(.snappy(duration: 0.25))) {
                    ForEach(SpendingPeriod.allCases) { period in
                        Text(period.title).tag(period)
                    }
                }
            } label: {
                HStack(spacing: 5) {
                    Text(selectedPeriod.title)
                        .font(.caption.weight(.medium))
                    Image(systemName: "chevron.down")
                        .font(.caption2.weight(.semibold))
                }
                .foregroundStyle(.primary)
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .background(theme.homePillBackground, in: Capsule())
                .overlay {
                    Capsule()
                        .strokeBorder(theme.homeCardBorder, lineWidth: 1)
                }
            }
            .accessibilityLabel("Período do gráfico: \(selectedPeriod.title)")
        }
    }
}

private struct CategoryLegendRow: View {
    @Environment(AppTheme.self) private var theme

    let item: CategorySpending
    let isDimmed: Bool

    var body: some View {
        HStack(spacing: 10) {
            Capsule()
                .fill(item.category.chartColor(in: theme))
                .frame(width: 4, height: 34)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 2) {
                Text("\(item.percentage)%")
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(.primary)
                    .contentTransition(.numericText())

                Text(item.category.title)
                    .font(.caption)
                    .foregroundStyle(theme.homeSecondaryText)
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
            }
        }
        .opacity(isDimmed ? 0.45 : 1.0)
        .accessibilityElement(children: .combine)
    }
}

private struct SpendingDonutChartView: View {
    @Environment(AppTheme.self) private var theme

    let breakdowns: [CategorySpending]
    let centerAmountText: String
    let centerSubtitle: String
    let selectedCategory: SubscriptionCategory?

    private var visibleBreakdowns: [CategorySpending] {
        breakdowns.filter { $0.percentage > 0 }
    }

    var body: some View {
        Chart(visibleBreakdowns) { item in
            let isSelected = selectedCategory == nil || selectedCategory == item.category
            SectorMark(
                angle: .value("Porcentagem", item.percentage),
                innerRadius: .ratio(0.68),
                outerRadius: selectedCategory == item.category ? .ratio(1.0) : .ratio(0.94),
                angularInset: 3
            )
            .cornerRadius(6)
            .foregroundStyle(item.category.chartColor(in: theme))
            .opacity(isSelected ? 1.0 : 0.35)
        }
        .chartLegend(.hidden)
        .chartBackground { _ in
            VStack(spacing: 2) {
                Text(centerAmountText)
                    .font(.system(.headline, design: .rounded, weight: .bold))
                    .foregroundStyle(.primary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
                    .contentTransition(.numericText())

                Text(centerSubtitle)
                    .font(.caption.weight(.medium))
                    .foregroundStyle(theme.homeSecondaryText)
                    .lineLimit(1)
            }
            .padding(.horizontal, 28)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Total \(centerSubtitle): \(centerAmountText)")
    }
}

#Preview("Breakdown") {
    @Previewable @State var period: SpendingPeriod = .thisMonth
    @Previewable @State var selectedCategory: SubscriptionCategory?

    let theme = AppTheme.preview
    let sampleBreakdowns = [
        CategorySpending(id: .entertainment, percentage: 56, amount: 106.70),
        CategorySpending(id: .productivity, percentage: 29, amount: 55.00),
        CategorySpending(id: .other, percentage: 15, amount: 29.90)
    ]

    SpendingBreakdownCardView(
        selectedPeriod: $period,
        breakdowns: sampleBreakdowns,
        centerAmountText: "R$ 191,60",
        centerSubtitle: selectedCategory?.title ?? "Total",
        selectedCategory: selectedCategory,
        onSelectCategory: { category in
            selectedCategory = selectedCategory == category ? nil : category
        }
    )
    .padding()
    .background(theme.homeBackgroundGradient)
    .environment(theme)
}
