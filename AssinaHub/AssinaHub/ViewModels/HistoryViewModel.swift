import Foundation
import Observation

@Observable
final class HistoryViewModel {

    enum Period: String, CaseIterable, Identifiable {
        case umMes = "Mês"
        case tresMeses = "3 meses"
        case seisMeses = "6 meses"

        var id: Self { self }

        var months: Int {
            switch self {
            case .umMes: 1
            case .tresMeses: 3
            case .seisMeses: 6
            }
        }
    }

    var selectedPeriod: Period = .seisMeses
    var selectedService: SubscriptionService?

    private let records: [PaymentRecord]
    private let calendar = Calendar.current

    init(service: HistoryService = HistoryService()) {
        records = service.fetchPayments()
    }

    // MARK: - Filtros

    // Pagamentos dentro do período selecionado (todos os serviços)
    var periodRecords: [PaymentRecord] {
        guard let start = periodStart else { return records }
        return records.filter { $0.date >= start }
    }

    // Pagamentos do período + serviço selecionado
    var filteredRecords: [PaymentRecord] {
        guard let selectedService else { return periodRecords }
        return periodRecords.filter { $0.service == selectedService }
    }

    private var periodStart: Date? {
        guard let currentMonth = calendar.dateInterval(of: .month, for: .now)?.start else { return nil }
        return calendar.date(byAdding: .month, value: -(selectedPeriod.months - 1), to: currentMonth)
    }

    // MARK: - Totais

    var periodTotal: Double {
        periodRecords.reduce(0) { $0 + $1.amount }
    }

    var filteredTotal: Double {
        filteredRecords.reduce(0) { $0 + $1.amount }
    }

    // Dados do gráfico de anel
    var serviceTotals: [ServiceTotal] {
        Dictionary(grouping: periodRecords, by: \.service)
            .map { ServiceTotal(service: $0.key, total: $0.value.reduce(0) { $0 + $1.amount }) }
            .sorted { $0.total > $1.total }
    }

    // Dados do gráfico de barras
    var monthlyTotals: [MonthTotal] {
        Dictionary(grouping: filteredRecords) { startOfMonth($0.date) }
            .map { MonthTotal(month: $0.key, total: $0.value.reduce(0) { $0 + $1.amount }) }
            .sorted { $0.month < $1.month }
    }

    var monthlyAverage: Double {
        guard !monthlyTotals.isEmpty else { return 0 }
        return filteredTotal / Double(monthlyTotals.count)
    }

    // Lista agrupada por mês (mais recente primeiro)
    var groupedByMonth: [(month: Date, records: [PaymentRecord])] {
        Dictionary(grouping: filteredRecords) { startOfMonth($0.date) }
            .map { (month: $0.key, records: $0.value.sorted { $0.date > $1.date }) }
            .sorted { $0.month > $1.month }
    }

    // MARK: - Ações

    func toggle(_ service: SubscriptionService) {
        selectedService = selectedService == service ? nil : service
    }

    // Converte o ângulo tocado no anel no serviço correspondente
    func service(forAngleValue value: Double) -> SubscriptionService? {
        var accumulated = 0.0
        for item in serviceTotals {
            accumulated += item.total
            if value <= accumulated { return item.service }
        }
        return nil
    }

    private func startOfMonth(_ date: Date) -> Date {
        calendar.dateInterval(of: .month, for: date)?.start ?? date
    }
}
