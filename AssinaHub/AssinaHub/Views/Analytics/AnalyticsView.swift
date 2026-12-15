import SwiftUI

struct AnalyticsView: View {
    @State private var viewModel: AnalyticsViewModel
    @State private var isVisible = false

    init(analyticsService: any AnalyticsServicing) {
        _viewModel = State(initialValue: AnalyticsViewModel(analyticsService: analyticsService))
    }

    init() {
        self.init(analyticsService: AnalyticsService())
    }

    /// Sobrecarga mantida para compatibilidade com a chamada existente na `MainTabView` sem alterá-la.
    init(subscriptionService: any SubscriptionServicing) {
        let isXcodePreview = ProcessInfo.processInfo.environment["XCODE_RUNNING_FOR_PREVIEWS"] == "1"
        let service: any AnalyticsServicing = isXcodePreview
            ? SubscriptionAnalyticsBridge(subscriptionService: subscriptionService)
            : AnalyticsService()
        self.init(analyticsService: service)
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
        .safeAreaInset(edge: .top) {
            if let notice = viewModel.mockNotice {
                mockNoticeBanner(notice)
            }
        }
        .animation(.easeInOut, value: viewModel.mockNotice)
        .appScreenBackground()
        .navigationTitle(AppTab.dashboard.title)
        .task {
            await viewModel.load()
        }
    }

    private func mockNoticeBanner(_ message: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "exclamationmark.icloud")
                .foregroundStyle(.orange)
            Text(message)
                .font(.footnote)
                .frame(maxWidth: .infinity, alignment: .leading)
            Button {
                viewModel.dismissMockNotice()
            } label: {
                Image(systemName: "xmark")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.secondary)
            }
            .accessibilityLabel("Fechar aviso")
        }
        .padding(12)
        .background(.orange.opacity(0.12), in: RoundedRectangle(cornerRadius: 12))
        .padding(.horizontal, 18)
        .padding(.top, 4)
        .transition(.move(edge: .top).combined(with: .opacity))
    }

    private var loadedContent: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 24) {
                SpendingInsightCardView(
                    items: viewModel.monthlySpending,
                    selectedMonth: $viewModel.selectedMonth,
                    selectedSpending: viewModel.selectedSpending,
                    changeFromPreviousMonth: viewModel.changeFromPreviousMonth,
                    isVisible: isVisible
                )
                .appearEffect(isVisible, delay: 0)

                CategorySpendingSectionView(
                    categories: viewModel.categories,
                    isVisible: isVisible
                )

                if let tip = viewModel.smartTip {
                    // Conectar a ação quando a tela de detalhe da assinatura existir
                    SmartTipCardView(
                        tip: tip,
                        isVisible: isVisible,
                        onTap: {}
                    )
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

#Preview("Carregado") {
    NavigationStack {
        AnalyticsView(analyticsService: MockAnalyticsService(mode: .sample))
    }
    .environment(AppTheme.preview)
}

#Preview("Vazio") {
    NavigationStack {
        AnalyticsView(analyticsService: MockAnalyticsService(mode: .empty))
    }
    .environment(AppTheme.preview)
}

#Preview("Erro") {
    NavigationStack {
        AnalyticsView(analyticsService: MockAnalyticsService(mode: .failure("Sem conexão com o servidor.")))
    }
    .environment(AppTheme.preview)
}

#Preview("Servidor fora (mock)") {
    struct InternalErrorService: AnalyticsServicing {
        func fetchActiveSubscriptions() async throws -> [Subscription] {
            throw APIError.serverError(statusCode: 500, message: "Erro interno no servidor.")
        }

        func fetchSpendingHistory(months: Int) async throws -> [MonthlySpending] {
            throw APIError.serverError(statusCode: 500, message: "Erro interno no servidor.")
        }
    }

    return NavigationStack {
        AnalyticsView(analyticsService: InternalErrorService())
    }
    .environment(AppTheme.preview)
}
