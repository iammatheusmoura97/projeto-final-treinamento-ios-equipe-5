import SwiftUI

struct SpendingInsightCardView: View {
    var title: String = "Visão de gastos"
    let items: [MonthlySpending]
    @Binding var selectedMonth: String?
    let selectedSpending: MonthlySpending?
    let changeFromPreviousMonth: Double?
    var accentColor: Color? = nil
    var isVisible: Bool = true

    init(
        title: String = "Visão de gastos",
        items: [MonthlySpending],
        selectedMonth: Binding<String?>,
        selectedSpending: MonthlySpending?,
        changeFromPreviousMonth: Double?,
        accentColor: Color? = nil,
        isVisible: Bool = true
    ) {
        self.title = title
        self.items = items
        _selectedMonth = selectedMonth
        self.selectedSpending = selectedSpending
        self.changeFromPreviousMonth = changeFromPreviousMonth
        self.accentColor = accentColor
        self.isVisible = isVisible
    }

    init(
        title: String = "Visão de gastos",
        items: [MonthlySpending],
        selectedMonth: Binding<String?>,
        accentColor: Color? = nil,
        isVisible: Bool = true
    ) {
        let resolved = SpendingHistoryChartView.resolveSelection(
            in: items,
            selectedLabel: selectedMonth.wrappedValue
        )
        self.init(
            title: title,
            items: items,
            selectedMonth: selectedMonth,
            selectedSpending: resolved.selected,
            changeFromPreviousMonth: resolved.changeFromPrevious,
            accentColor: accentColor,
            isVisible: isVisible
        )
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.headline.weight(.semibold))

            Text(displayedAmount, format: .currency(code: "BRL").locale(AppFormatters.brazilianLocale))
                .font(.system(.title3, design: .rounded, weight: .bold))
                .contentTransition(.numericText(value: displayedAmount))
                .animation(.snappy(duration: 0.5), value: displayedAmount)

            SpendingHistoryChartView(
                items: items,
                selectedMonth: $selectedMonth,
                selectedSpending: selectedSpending,
                changeFromPreviousMonth: changeFromPreviousMonth,
                accentColor: accentColor,
                isVisible: isVisible
            )
            .frame(height: 140)
            .padding(.top, 8)
        }
        .surfaceCard()
    }

    /// Conta a partir de zero quando a tela aparece.
    private var displayedAmount: Double {
        isVisible ? selectedSpending?.value ?? 0 : 0
    }
}

#Preview("Visão de Gastos") {
    @Previewable @State var selectedMonth: String?

    let theme = AppTheme.preview
    let items = MockSubscriptionService.sampleSpendingHistory(months: 6)

    SpendingInsightCardView(items: items, selectedMonth: $selectedMonth)
        .padding()
        .background(theme.homeBackgroundGradient)
        .environment(theme)
}
