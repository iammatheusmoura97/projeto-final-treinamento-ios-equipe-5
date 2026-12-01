import Charts
import SwiftUI

struct AnalyticsView: View {
    @State private var viewModel = AnalyticsViewModel()
    @State private var isVisible = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                SpendingInsightCard(viewModel: viewModel, isVisible: isVisible)
                    .appearEffect(isVisible, delay: 0)

                VStack(alignment: .leading, spacing: 12) {
                    Text("Gastos por categoria")
                        .font(.title3)
                        .accessibilityAddTraits(.isHeader)
                        .appearEffect(isVisible, delay: 0.1)

                    // Rows enter one after another
                    ForEach(Array(viewModel.categories.enumerated()), id: \.element.id) { index, category in
                        CategoryRow(item: category, currency: viewModel.currency, isVisible: isVisible)
                            .appearEffect(isVisible, delay: 0.15 + Double(index) * 0.06)
                    }
                }

                if let tip = viewModel.smartTip {
                    SmartTipCard(tip: tip, isVisible: isVisible)
                        .appearEffect(isVisible, delay: 0.2 + Double(viewModel.categories.count) * 0.06)
                }
            }
            .padding(20)
        }
        .background(AppTheme.background.ignoresSafeArea())
        .onAppear { isVisible = true }
        .navigationTitle("Dashboard")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Spending Insight

private struct SpendingInsightCard: View {
    let viewModel: AnalyticsViewModel
    let isVisible: Bool

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let lineColor = Color(red: 0.36, green: 0.55, blue: 0.85)

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Visão de gastos")
                .font(.headline.weight(.regular))
            Text(displayedAmount, format: .currency(code: viewModel.currency))
                .font(.title3.bold())
                .contentTransition(.numericText(value: displayedAmount))
                .animation(.snappy(duration: 0.5), value: displayedAmount)

            chart
                .frame(height: 140)
                .padding(.top, 8)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: AppTheme.cornerRadius))
    }

    /// Counts up from zero when the screen appears.
    private var displayedAmount: Double {
        isVisible ? viewModel.selectedSpending?.amount ?? 0 : 0
    }

    private var chart: some View {
        Chart {
            ForEach(viewModel.monthlySpending) { item in
                AreaMark(
                    x: .value("Mês", item.label),
                    y: .value("Valor", item.amount)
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
                    x: .value("Mês", item.label),
                    y: .value("Valor", item.amount)
                )
                .interpolationMethod(.catmullRom)
                .foregroundStyle(lineColor)
                .lineStyle(StrokeStyle(lineWidth: 2))
            }

            if let selected = viewModel.selectedSpending {
                RuleMark(x: .value("Mês", selected.label))
                    .foregroundStyle(.primary)
                    .lineStyle(StrokeStyle(lineWidth: 2))
                    .annotation(position: .top, overflowResolution: .init(x: .fit, y: .disabled)) {
                        changeBadge
                    }

                PointMark(
                    x: .value("Mês", selected.label),
                    y: .value("Valor", selected.amount)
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
        .sensoryFeedback(.selection, trigger: viewModel.selectedMonth)
        // Draws the line from left to right on appear. Taller than the chart so the badge is not clipped.
        .mask(alignment: .leading) {
            GeometryReader { proxy in
                Rectangle()
                    .frame(width: isVisible ? proxy.size.width : 0, height: proxy.size.height + 120)
                    .offset(y: -60)
            }
        }
        .animation(reduceMotion ? nil : .easeOut(duration: 0.9).delay(0.2), value: isVisible)
    }

    @ViewBuilder
    private var changeBadge: some View {
        if let change = viewModel.changeFromPreviousMonth {
            Label {
                Text("\(abs(change), format: .percent.precision(.fractionLength(0))) vs mês anterior")
                    .contentTransition(.numericText(value: change))
            } icon: {
                Image(systemName: change >= 0 ? "arrow.up" : "arrow.down")
                    .contentTransition(.symbolEffect(.replace))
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
    let isVisible: Bool

    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: item.category.systemImage)
                .font(.title3)
                .foregroundStyle(Color.accentColor)
                .frame(width: 44, height: 44)
                .background(AppTheme.background, in: RoundedRectangle(cornerRadius: 12))

            VStack(alignment: .leading, spacing: 4) {
                Text(item.category.title)
                Text("\(item.amount, format: .currency(code: currency))/mês")
                    .font(.subheadline.weight(.medium))
            }

            Spacer()

            ShareRing(share: item.share, isVisible: isVisible)
        }
        .padding(16)
        .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: AppTheme.cornerRadius))
        .accessibilityElement(children: .combine)
    }
}

private struct ShareRing: View {
    let share: Double
    let isVisible: Bool

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Fills from zero when the screen appears.
    private var displayedShare: Double { isVisible ? share : 0 }

    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.secondary.opacity(0.2), lineWidth: 3)
            Circle()
                .trim(from: 0, to: displayedShare)
                .stroke(Color.accentColor, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                .rotationEffect(.degrees(-90))
            Text(displayedShare, format: .percent.precision(.fractionLength(0)))
                .font(.caption2)
                .foregroundStyle(.secondary)
                .contentTransition(.numericText(value: displayedShare))
        }
        .frame(width: 40, height: 40)
        .animation(reduceMotion ? nil : .smooth(duration: 0.8).delay(0.3), value: isVisible)
    }
}

// MARK: - Smart Tip

private struct SmartTipCard: View {
    let tip: SmartTip
    let isVisible: Bool

    var body: some View {
        // Hook up the action when the subscription detail screen exists
        Button {} label: {
            HStack(spacing: 16) {
                Image(systemName: "lightbulb.max")
                    .symbolEffect(.bounce, options: .speed(0.8), value: isVisible)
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
        .buttonStyle(PressableButtonStyle())
    }
}

/// Shrinks the card a little while pressed.
private struct PressableButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.spring(duration: 0.25, bounce: 0.3), value: configuration.isPressed)
    }
}

// MARK: - Appear animation

private struct AppearEffect: ViewModifier {
    let isVisible: Bool
    let delay: Double

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .opacity(isVisible ? 1 : 0)
            // With Reduce Motion on, only fade
            .offset(y: isVisible || reduceMotion ? 0 : 20)
            .animation(.spring(duration: 0.55, bounce: 0.25).delay(reduceMotion ? 0 : delay), value: isVisible)
    }
}

private extension View {
    func appearEffect(_ isVisible: Bool, delay: Double) -> some View {
        modifier(AppearEffect(isVisible: isVisible, delay: delay))
    }
}

#Preview {
    NavigationStack {
        AnalyticsView()
    }
}
