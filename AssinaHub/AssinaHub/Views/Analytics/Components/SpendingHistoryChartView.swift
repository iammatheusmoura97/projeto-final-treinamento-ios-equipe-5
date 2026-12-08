import Charts
import SwiftUI

struct SpendingHistoryChartView: View {
    let items: [MonthlySpending]
    @Binding var selectedMonth: String?
    let selectedSpending: MonthlySpending?
    let changeFromPreviousMonth: Double?
    var accentColor: Color? = nil
    var isVisible: Bool = true

    @Environment(AppTheme.self) private var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var lineColor: Color {
        accentColor ?? theme.chartEntertainment
    }

    init(
        items: [MonthlySpending],
        selectedMonth: Binding<String?>,
        selectedSpending: MonthlySpending?,
        changeFromPreviousMonth: Double?,
        accentColor: Color? = nil,
        isVisible: Bool = true
    ) {
        self.items = items
        _selectedMonth = selectedMonth
        self.selectedSpending = selectedSpending
        self.changeFromPreviousMonth = changeFromPreviousMonth
        self.accentColor = accentColor
        self.isVisible = isVisible
    }

    init(
        items: [MonthlySpending],
        selectedMonth: Binding<String?>,
        accentColor: Color? = nil,
        isVisible: Bool = true
    ) {
        let resolved = Self.resolveSelection(in: items, selectedLabel: selectedMonth.wrappedValue)
        self.init(
            items: items,
            selectedMonth: selectedMonth,
            selectedSpending: resolved.selected,
            changeFromPreviousMonth: resolved.changeFromPrevious,
            accentColor: accentColor,
            isVisible: isVisible
        )
    }

    var body: some View {
        Chart {
            ForEach(items) { item in
                AreaMark(
                    x: .value("Mês", item.label),
                    y: .value("Valor", item.value)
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
                    y: .value("Valor", item.value)
                )
                .interpolationMethod(.catmullRom)
                .foregroundStyle(lineColor)
                .lineStyle(StrokeStyle(lineWidth: 2))
            }

            if let selected = selectedSpending {
                RuleMark(x: .value("Mês", selected.label))
                    .foregroundStyle(.primary)
                    .lineStyle(StrokeStyle(lineWidth: 2))
                    .annotation(position: .top, overflowResolution: .init(x: .fit, y: .disabled)) {
                        changeBadge
                    }

                PointMark(
                    x: .value("Mês", selected.label),
                    y: .value("Valor", selected.value)
                )
                .symbol {
                    Circle()
                        .strokeBorder(.primary, lineWidth: 3)
                        .background(Circle().fill(theme.homeCardBackground))
                        .frame(width: 14, height: 14)
                }
            }
        }
        .chartYAxis(.hidden)
        .chartYScale(domain: .automatic(includesZero: false))
        .chartXAxis {
            AxisMarks { _ in
                AxisValueLabel()
                    .foregroundStyle(theme.homeSecondaryText)
            }
        }
        // Mantém o último mês selecionado quando o arraste termina (seleção vira nil)
        .chartXSelection(value: Binding(
            get: { selectedMonth },
            set: { if let month = $0 { selectedMonth = month } }
        ))
        .animation(.easeInOut(duration: 0.2), value: selectedMonth)
        .sensoryFeedback(.selection, trigger: selectedMonth)
        // Desenha a linha da esquerda para a direita. Mais alta que o gráfico para não cortar o badge.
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
        if let change = changeFromPreviousMonth {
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
            .background(lineColor, in: Capsule())
        }
    }

    static func resolveSelection(
        in items: [MonthlySpending],
        selectedLabel: String?
    ) -> (selected: MonthlySpending?, changeFromPrevious: Double?) {
        let selected = items.first { $0.label == selectedLabel } ?? items.last
        guard let selected,
              let index = items.firstIndex(of: selected),
              index > 0 else {
            return (selected, nil)
        }
        let previous = items[index - 1].value
        guard previous > 0 else { return (selected, nil) }
        return (selected, (selected.value - previous) / previous)
    }
}

#Preview("Gráfico de Gastos") {
    @Previewable @State var selectedMonth: String?

    let theme = AppTheme.preview
    let items = MockSubscriptionService.sampleSpendingHistory(months: 6)

    SpendingHistoryChartView(items: items, selectedMonth: $selectedMonth)
        .frame(height: 140)
        .padding()
        .background(theme.homeCardBackground)
        .environment(theme)
}
