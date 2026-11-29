import SwiftUI
import Charts

struct HistoryView: View {
    @State private var viewModel = HistoryViewModel()

    var body: some View {
        List {
            Section {
                Picker("Período", selection: $viewModel.selectedPeriod) {
                    ForEach(HistoryViewModel.Period.allCases) { period in
                        Text(period.rawValue).tag(period)
                    }
                }
                .pickerStyle(.segmented)
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets())
            }

            Section("Gastos por serviço") {
                ServiceRingChart(viewModel: viewModel)
            }

            Section("Gastos por mês") {
                MonthlyBarChart(viewModel: viewModel)
            }

            if viewModel.filteredRecords.isEmpty {
                ContentUnavailableView(
                    "Nenhum pagamento",
                    systemImage: "creditcard",
                    description: Text("Não há pagamentos para o filtro selecionado.")
                )
            } else {
                ForEach(viewModel.groupedByMonth, id: \.month) { group in
                    Section {
                        ForEach(group.records) { record in
                            PaymentRow(record: record)
                        }
                    } header: {
                        HStack {
                            Text(group.month, format: .dateTime.month(.wide).year())
                            Spacer()
                            Text(group.records.reduce(0) { $0 + $1.amount }, format: .currency(code: "BRL"))
                        }
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("Histórico")
        .toolbar {
            if viewModel.selectedService != nil {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Limpar filtro") {
                        withAnimation { viewModel.selectedService = nil }
                    }
                }
            }
        }
        .animation(.default, value: viewModel.selectedPeriod)
        .animation(.default, value: viewModel.selectedService)
        // Garante datas e moeda em português (ex.: "R$ 23,90", "novembro de 2026")
        .environment(\.locale, Locale(identifier: "pt_BR"))
    }
}

// MARK: - Logo da marca (Simple Icons) com fallback

struct ServiceLogo: View {
    let service: SubscriptionService
    var size: CGFloat = 36

    var body: some View {
        ZStack {
            // Fundo branco fixo (estilo ícone de app) para a logo colorida aparecer
            // também no modo escuro — a do HBO Max, por exemplo, é preta.
            Rectangle().fill(.white)

            AsyncImage(url: service.logoURL) { phase in
                switch phase {
                case .success(let image):
                    // Logo colorida (cor oficial da marca)
                    image
                        .resizable()
                        .scaledToFit()
                        .padding(size * 0.18)
                case .failure:
                    // 404 (marca não encontrada) ou sem internet: imagem genérica
                    Image(systemName: "play.rectangle.fill")
                        .resizable()
                        .scaledToFit()
                        .foregroundStyle(.gray)
                        .padding(size * 0.22)
                default:
                    ProgressView()
                        .controlSize(.mini)
                }
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: size * 0.24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: size * 0.24, style: .continuous)
                .strokeBorder(.black.opacity(0.08), lineWidth: 0.5)
        )
        .accessibilityLabel(service.name)
    }
}

// MARK: - Gráfico de anel (SectorMark)

private struct ServiceRingChart: View {
    let viewModel: HistoryViewModel
    @State private var selectedAngle: Double?

    var body: some View {
        VStack(spacing: 16) {
            Chart(viewModel.serviceTotals) { item in
                SectorMark(
                    angle: .value("Total", item.total),
                    innerRadius: .ratio(0.62),
                    angularInset: 1.5
                )
                .cornerRadius(4)
                .foregroundStyle(item.service.brandColor.gradient)
                .opacity(isHighlighted(item.service) ? 1 : 0.3)
            }
            .chartAngleSelection(value: $selectedAngle)
            .onChange(of: selectedAngle) { _, newValue in
                guard let newValue,
                      let service = viewModel.service(forAngleValue: newValue) else { return }
                viewModel.toggle(service)
            }
            .chartBackground { proxy in
                GeometryReader { geometry in
                    if let plotFrame = proxy.plotFrame {
                        let frame = geometry[plotFrame]
                        VStack(spacing: 4) {
                            if let selected = viewModel.selectedService {
                                ServiceLogo(service: selected, size: 32)
                            } else {
                                Text("Total")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Text(centerValue, format: .currency(code: "BRL"))
                                .font(.title3.bold())
                                .contentTransition(.numericText())
                        }
                        .position(x: frame.midX, y: frame.midY)
                    }
                }
            }
            .frame(height: 220)

            // Legenda com as logos (também serve como filtro)
            VStack(spacing: 8) {
                ForEach(viewModel.serviceTotals) { item in
                    Button {
                        viewModel.toggle(item.service)
                    } label: {
                        HStack(spacing: 10) {
                            ServiceLogo(service: item.service, size: 24)
                            Text(item.service.name)
                                .font(.subheadline)
                            Spacer()
                            Text(item.total, format: .currency(code: "BRL"))
                                .font(.subheadline.monospacedDigit())
                            Text(percent(of: item.total), format: .percent.precision(.fractionLength(0)))
                                .font(.caption.monospacedDigit())
                                .foregroundStyle(.secondary)
                                .frame(width: 36, alignment: .trailing)
                        }
                        .contentShape(Rectangle())
                        .opacity(isHighlighted(item.service) ? 1 : 0.4)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(.vertical, 8)
    }

    private var centerValue: Double {
        guard let selected = viewModel.selectedService else { return viewModel.periodTotal }
        return viewModel.serviceTotals.first { $0.service == selected }?.total ?? 0
    }

    private func isHighlighted(_ service: SubscriptionService) -> Bool {
        viewModel.selectedService == nil || viewModel.selectedService == service
    }

    private func percent(of value: Double) -> Double {
        viewModel.periodTotal > 0 ? value / viewModel.periodTotal : 0
    }
}

// MARK: - Gráfico de barras (BarMark, como na Aula 17)

private struct MonthlyBarChart: View {
    let viewModel: HistoryViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading) {
                    Text("Total no período")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(viewModel.filteredTotal, format: .currency(code: "BRL"))
                        .font(.headline)
                }
                Spacer()
                VStack(alignment: .trailing) {
                    Text("Média mensal")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(viewModel.monthlyAverage, format: .currency(code: "BRL"))
                        .font(.headline)
                }
            }

            Chart {
                ForEach(viewModel.monthlyTotals) { item in
                    BarMark(
                        x: .value("Mês", item.month, unit: .month),
                        y: .value("Gasto", item.total)
                    )
                    .foregroundStyle((viewModel.selectedService?.brandColor ?? .blue).gradient)
                    .cornerRadius(6)
                }

                if viewModel.monthlyTotals.count > 1 {
                    RuleMark(y: .value("Média", viewModel.monthlyAverage))
                        .lineStyle(StrokeStyle(lineWidth: 1, dash: [4, 4]))
                        .foregroundStyle(.secondary)
                }
            }
            .chartXAxis {
                AxisMarks(values: .stride(by: .month)) { _ in
                    AxisValueLabel(format: .dateTime.month(.abbreviated), centered: true)
                }
            }
            .chartYAxis {
                AxisMarks { value in
                    AxisGridLine()
                    AxisValueLabel {
                        if let amount = value.as(Double.self) {
                            Text("R$ \(Int(amount))")
                        }
                    }
                }
            }
            .frame(height: 180)
        }
        .padding(.vertical, 8)
    }
}

// MARK: - Linha do histórico

private struct PaymentRow: View {
    let record: PaymentRecord

    var body: some View {
        HStack(spacing: 12) {
            ServiceLogo(service: record.service, size: 40)

            VStack(alignment: .leading, spacing: 2) {
                Text(record.service.name)
                    .font(.body.weight(.medium))
                Text(record.cycle.description)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                Text(record.amount, format: .currency(code: "BRL"))
                    .font(.body.weight(.semibold))
                Text(record.date, format: .dateTime.day().month(.abbreviated))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    NavigationStack {
        HistoryView()
    }
}
