import Foundation

// Serviço mock: gera os pagamentos dos últimos meses.
// Depois pode ser trocado pela API mock / persistência real.
struct HistoryService {

    private struct MockSubscription {
        let service: SubscriptionService
        let cycle: BillingCycle
        let price: Double
        let billingDay: Int
        // Para assinaturas anuais: em qual mês (1...12) é cobrada
        var billingMonth: Int? = nil
    }

    // Valores aproximados dos planos no Brasil (mock)
    private let subscriptions: [MockSubscription] = [
        MockSubscription(service: .spotify, cycle: .mensal, price: 23.90, billingDay: 10),
        MockSubscription(service: .netflix, cycle: .mensal, price: 44.90, billingDay: 5),
        MockSubscription(service: .hboMax, cycle: .mensal, price: 39.90, billingDay: 18),
        MockSubscription(service: .youtubePremium, cycle: .mensal, price: 26.90, billingDay: 22),
        MockSubscription(service: .primeVideo, cycle: .anual, price: 166.80, billingDay: 12, billingMonth: 8)
    ]

    func fetchPayments(monthsBack: Int = 6, referenceDate: Date = .now) -> [PaymentRecord] {
        let calendar = Calendar.current
        var records: [PaymentRecord] = []

        for offset in 0..<monthsBack {
            guard let monthDate = calendar.date(byAdding: .month, value: -offset, to: referenceDate) else { continue }
            let components = calendar.dateComponents([.year, .month], from: monthDate)

            for subscription in subscriptions {
                if let billingMonth = subscription.billingMonth, billingMonth != components.month {
                    continue
                }

                var paymentComponents = components
                paymentComponents.day = subscription.billingDay

                guard let date = calendar.date(from: paymentComponents),
                      date <= referenceDate else { continue }

                records.append(
                    PaymentRecord(
                        service: subscription.service,
                        cycle: subscription.cycle,
                        amount: subscription.price,
                        date: date
                    )
                )
            }
        }

        return records.sorted { $0.date > $1.date }
    }
}
