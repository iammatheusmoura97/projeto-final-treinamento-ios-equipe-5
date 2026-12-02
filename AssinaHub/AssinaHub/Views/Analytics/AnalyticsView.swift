import Charts
import SwiftUI

struct AnalyticsView: View {
    @State private var viewModel: AnalyticsViewModel
    @State private var isVisible = false

    init(subscriptionService: any SubscriptionServicing) {
        _viewModel = State(initialValue: AnalyticsViewModel(subscriptionService: subscriptionService))
    }

    var body: some View {
        Group {
            switch viewModel.loadState {
            case .idle, .loading:
                ProgressView("Carregando gastos…")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            case let .failed(message):
                ContentUnavailableView {
                    Label("Não foi possível carregar", systemImage: "exclamationmark.triangle")
                } description: {
                    Text(message)
                } actions: {
                    Button("Tentar novamente") {
                        Task { await viewModel.load(force: true) }
                    }
                    .buttonStyle(.borderedProminent)
                }
            case .loaded:
                if viewModel.monthlySpending.isEmpty && viewModel.categories.isEmpty {
                    ContentUnavailableView(
                        "Sem gastos ainda",
                        systemImage: AppTab.dashboard.systemImage,
                        description: Text("Adicione assinaturas para ver seus gráficos de gastos.")
                    )
                } else {
                    loadedContent
                }
            }
        }
        .appScreenBackground()
        .navigationTitle(AppTab.dashboard.title)
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await viewModel.load()
        }
    }

    private var loadedContent: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 24) {
                SpendingInsightCard(viewModel: viewModel, isVisible: isVisible)
                    .appearEffect(isVisible, delay: 0)

                VStack(alignment: .leading, spacing: 12) {
                    Text("Gastos por categoria")
                        .font(.headline.weight(.semibold))
                        .appearEffect(isVisible, delay: 0.1)

                    // As linhas entram uma depois da outra
                    ForEach(Array(viewModel.categories.enumerated()), id: \.element.id) { index, category in
                        CategoryRow(item: category, isVisible: isVisible)
                            .appearEffect(isVisible, delay: 0.15 + Double(index) * 0.06)
                    }
                }

                if let tip = viewModel.smartTip {
                    SmartTipCard(tip: tip, isVisible: isVisible)
                        .appearEffect(isVisible, delay: 0.2 + Double(viewModel.categories.count) * 0.06)
                }
            }
            .padding(.horizontal, 18)
            .padding(.top, 8)
            .padding(.bottom, 32)
        }
        .refreshable {
            await viewModel.load(force: true)
        }
        .onAppear { isVisible = true }
    }
}

// MARK: - Card style

private struct AnalyticsCardModifier: ViewModifier {
    @Environment(AppTheme.self) private var theme

    func body(content: Content) -> some View {
        content
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(theme.homeCardBackground, in: RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous)
                    .strokeBorder(theme.homeCardBorder, lineWidth: 1)
            }
    }
}

private extension View {
    func analyticsCard() -> some View {
        modifier(AnalyticsCardModifier())
    }
}

// MARK: - Spending Insight

private struct SpendingInsightCard: View {
    let viewModel: AnalyticsViewModel
    let isVisible: Bool

    @Environment(AppTheme.self) private var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var lineColor: Color { theme.chartEntertainment }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Visão de gastos")
                .font(.headline.weight(.semibold))
            Text(displayedAmount, format: .currency(code: "BRL").locale(AppFormatters.brazilianLocale))
                .font(.system(.title3, design: .rounded, weight: .bold))
                .contentTransition(.numericText(value: displayedAmount))
                .animation(.snappy(duration: 0.5), value: displayedAmount)

            chart
                .frame(height: 140)
                .padding(.top, 8)
        }
        .analyticsCard()
    }

    /// Conta a partir de zero quando a tela aparece.
    private var displayedAmount: Double {
        isVisible ? viewModel.selectedSpending?.value ?? 0 : 0
    }

    private var chart: some View {
        Chart {
            ForEach(viewModel.monthlySpending) { item in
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

            if let selected = viewModel.selectedSpending {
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
            get: { viewModel.selectedMonth },
            set: { if let month = $0 { viewModel.selectedMonth = month } }
        ))
        .animation(.easeInOut(duration: 0.2), value: viewModel.selectedMonth)
        .sensoryFeedback(.selection, trigger: viewModel.selectedMonth)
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
            .background(theme.chartEntertainment, in: Capsule())
        }
    }
}

// MARK: - Category Breakdown

private struct CategoryRow: View {
    let item: CategorySpending
    let isVisible: Bool

    @Environment(AppTheme.self) private var theme

    var body: some View {
        let color = item.category.chartColor(in: theme)

        HStack(spacing: 16) {
            Image(systemName: item.category.systemImage)
                .font(.title3)
                .foregroundStyle(color)
                .frame(width: 44, height: 44)
                .background(theme.homeIconBadgeBackground, in: RoundedRectangle(cornerRadius: 12, style: .continuous))

            VStack(alignment: .leading, spacing: 4) {
                Text(item.category.title)
                    .font(.subheadline.weight(.semibold))
                Text("\(AppFormatters.currency(item.amount))/mês")
                    .font(.caption)
                    .foregroundStyle(theme.homeSecondaryText)
            }

            Spacer()

            ShareRing(share: Double(item.percentage) / 100, color: color, isVisible: isVisible)
        }
        .analyticsCard()
    }
}

private struct ShareRing: View {
    let share: Double
    let color: Color
    let isVisible: Bool

    @Environment(AppTheme.self) private var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Preenche a partir de zero quando a tela aparece.
    private var displayedShare: Double { isVisible ? share : 0 }

    var body: some View {
        ZStack {
            Circle()
                .stroke(theme.homeDivider, lineWidth: 3)
            Circle()
                .trim(from: 0, to: displayedShare)
                .stroke(color, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                .rotationEffect(.degrees(-90))
            Text(displayedShare, format: .percent.precision(.fractionLength(0)))
                .font(.caption2)
                .foregroundStyle(theme.homeSecondaryText)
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

    @Environment(AppTheme.self) private var theme

    var body: some View {
        // Conectar a ação quando a tela de detalhe da assinatura existir
        Button {} label: {
            HStack(spacing: 16) {
                Image(systemName: "lightbulb.max")
                    .symbolEffect(.bounce, options: .speed(0.8), value: isVisible)
                    .font(.title2)
                    .foregroundStyle(.white)
                    .frame(width: 52, height: 52)
                    .background(theme.chartEntertainment, in: RoundedRectangle(cornerRadius: 12, style: .continuous))

                VStack(alignment: .leading, spacing: 4) {
                    Text(tip.title)
                        .font(.headline.weight(.semibold))
                        .foregroundStyle(.primary)
                    Text(tip.message)
                        .font(.caption)
                        .foregroundStyle(theme.homeSecondaryText)
                        .multilineTextAlignment(.leading)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .foregroundStyle(theme.homeSecondaryText)
            }
            .analyticsCard()
        }
        .buttonStyle(PressableButtonStyle())
    }
}

/// Encolhe um pouco o card enquanto pressionado.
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
            // Com Reduzir Movimento ativo, apenas faz fade
            .offset(y: isVisible || reduceMotion ? 0 : 20)
            .animation(.spring(duration: 0.55, bounce: 0.25).delay(reduceMotion ? 0 : delay), value: isVisible)
    }
}

private extension View {
    func appearEffect(_ isVisible: Bool, delay: Double) -> some View {
        modifier(AppearEffect(isVisible: isVisible, delay: delay))
    }
}

#Preview("Carregado") {
    NavigationStack {
        AnalyticsView(subscriptionService: MockSubscriptionService(mode: .sample))
    }
    .environment(AppTheme.preview)
}

#Preview("Vazio") {
    NavigationStack {
        AnalyticsView(subscriptionService: MockSubscriptionService(mode: .empty))
    }
    .environment(AppTheme.preview)
}

#Preview("Erro") {
    NavigationStack {
        AnalyticsView(subscriptionService: MockSubscriptionService(mode: .failure("Sem conexão com o servidor.")))
    }
    .environment(AppTheme.preview)
}
