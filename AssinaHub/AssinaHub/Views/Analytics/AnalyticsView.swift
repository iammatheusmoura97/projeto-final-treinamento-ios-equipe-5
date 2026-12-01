import Charts
import SwiftUI

struct AnalyticsView: View {
    @State private var viewModel = AnalyticsViewModel()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                SpendingInsightCard(viewModel: viewModel)

                VStack(alignment: .leading, spacing: 12) {
                    Text("Category Breakdown")
                        .font(.title3)
                        .accessibilityAddTraits(.isHeader)

                    ForEach(viewModel.categories) { category in
                        CategoryRow(item: category, currency: viewModel.currency)
                    }
                }

                if let tip = viewModel.smartTip {
                    SmartTipCard(tip: tip)
                }
            }
            .padding(20)
        }
        .background(AppTheme.background.ignoresSafeArea())
        .navigationTitle("Analytics")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Spending Insight

private struct SpendingInsightCard: View {
    let viewModel: AnalyticsViewModel

    private let lineColor = Color(red: 0.36, green: 0.55, blue: 0.85)

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Spending Insight")
                .font(.headline.weight(.regular))
            Text(viewModel.selectedSpending?.amount ?? 0, format: .currency(code: viewModel.currency))
                .font(.title3.bold())
                .contentTransition(.numericText())

            chart
                .frame(height: 140)
                .padding(.top, 8)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: AppTheme.cornerRadius))
    }

    private var chart: some View {
        Chart {
            ForEach(viewModel.monthlySpending) { item in
                AreaMark(
                    x: .value("Month", item.label),
                    y: .value("Amount", item.amount)
                )
                .interpolationMethod(.catmullRom)
                .foregroundStyle(
                    LinearGradient(
                        colors: [lineColor.opacity(0.35), lineColor.opacity(0.05)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )

                LineMark(
                    x: .value("Month", item.label),
                    y: .value("Amount", item.amount)
                )
                .interpolationMethod(.catmullRom)
                .foregroundStyle(lineColor)
                .lineStyle(StrokeStyle(lineWidth: 2))
            }

            if let selected = viewModel.selectedSpending {
                RuleMark(x: .value("Month", selected.label))
                    .foregroundStyle(.primary)
                    .lineStyle(StrokeStyle(lineWidth: 2))
                    .annotation(position: .top, overflowResolution: .init(x: .fit, y: .disabled)) {
                        changeBadge
                    }

                PointMark(
                    x: .value("Month", selected.label),
                    y: .value("Amount", selected.amount)
                )
                .symbol {
                    Circle()
                        .strokeBorder(.primary, lineWidth: 3)
                        .background(Circle().fill(AppTheme.surface))
                        .frame(width: 14, height: 14)
                }
            }
        }
        .chartYAxis(.hidden)
        .chartYScale(domain: .automatic(includesZero: false))
        .chartXAxis {
            AxisMarks { _ in
                AxisValueLabel()
                    .foregroundStyle(.secondary)
            }
        }
        // Keep the last selected month when the drag ends (selection becomes nil)
        .chartXSelection(value: Binding(
            get: { viewModel.selectedMonth },
            set: { if let month = $0 { viewModel.selectedMonth = month } }
        ))
        .animation(.easeInOut(duration: 0.2), value: viewModel.selectedMonth)
    }

    @ViewBuilder
    private var changeBadge: some View {
        if let change = viewModel.changeFromPreviousMonth {
            Label {
                Text("\(abs(change), format: .percent.precision(.fractionLength(0))) vs last month")
            } icon: {
                Image(systemName: change >= 0 ? "arrow.up" : "arrow.down")
            }
            .font(.caption2.weight(.medium))
            .foregroundStyle(.white)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(.black, in: Capsule())
        }
    }
}

// MARK: - Category Breakdown

private struct CategoryRow: View {
    let item: CategorySpending
    let currency: String

    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: item.category.systemImage)
                .font(.title3)
                .foregroundStyle(Color.accentColor)
                .frame(width: 44, height: 44)
                .background(AppTheme.background, in: RoundedRectangle(cornerRadius: 12))

            VStack(alignment: .leading, spacing: 4) {
                Text(item.category.title)
                Text("\(item.amount, format: .currency(code: currency))/mo")
                    .font(.subheadline.weight(.medium))
            }

            Spacer()

            ShareRing(share: item.share)
        }
        .padding(16)
        .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: AppTheme.cornerRadius))
        .accessibilityElement(children: .combine)
    }
}

private struct ShareRing: View {
    let share: Double

    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.secondary.opacity(0.2), lineWidth: 3)
            Circle()
                .trim(from: 0, to: share)
                .stroke(Color.accentColor, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                .rotationEffect(.degrees(-90))
            Text(share, format: .percent.precision(.fractionLength(0)))
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(width: 40, height: 40)
    }
}

// MARK: - Smart Tip

private struct SmartTipCard: View {
    let tip: SmartTip

    var body: some View {
        // Hook up the action when the subscription detail screen exists
        Button {} label: {
            HStack(spacing: 16) {
                Image(systemName: "lightbulb.max")
                    .font(.title2)
                    .foregroundStyle(.white)
                    .frame(width: 52, height: 52)
                    .background(.black, in: RoundedRectangle(cornerRadius: 12))

                VStack(alignment: .leading, spacing: 4) {
                    Text(tip.title)
                        .font(.headline.weight(.regular))
                    Text(tip.message)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.leading)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .foregroundStyle(.secondary)
            }
            .padding(16)
            .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: AppTheme.cornerRadius))
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    NavigationStack {
        AnalyticsView()
    }
}
