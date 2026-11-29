import Foundation
import SwiftUI

// Serviço de assinatura (streaming)
struct SubscriptionService: Identifiable, Hashable {
    let id: String           // slug do Simple Icons (ex.: "spotify")
    let name: String
    let brandColor: Color    // fundo da logo e cor da fatia no gráfico de anel
    // Slug do Simple Icons (ex.: "spotify")
    let simpleIconSlug: String

    // Logo via Simple Icons (só entrega SVG) convertida para PNG pelo wsrv.nl,
    // porque o AsyncImage não desenha SVG. Nenhum dos dois precisa de chave.
    // Sem cor no caminho, o Simple Icons devolve a logo na cor oficial da marca.
    // Se a marca não existir, a requisição dá 404 e a tela mostra a imagem genérica.
    // Ex.: https://wsrv.nl/?url=cdn.simpleicons.org/spotify&w=128&h=128&output=png
    var logoURL: URL? {
        URL(string: "https://wsrv.nl/?url=cdn.simpleicons.org/\(simpleIconSlug)&w=128&h=128&output=png")
    }
}

// As marcas continuam sendo dos respectivos donos (uso só ilustrativo).
extension SubscriptionService {
    static let spotify = SubscriptionService(id: "spotify", name: "Spotify", brandColor: Color(red: 0.11, green: 0.73, blue: 0.33), simpleIconSlug: "spotify")
    static let netflix = SubscriptionService(id: "netflix", name: "Netflix", brandColor: Color(red: 0.56, green: 0.04, blue: 0.07), simpleIconSlug: "netflix")
    // A Amazon não está no Simple Icons → 404 → imagem genérica
    static let primeVideo = SubscriptionService(id: "primevideo", name: "Amazon Prime", brandColor: Color(red: 0.00, green: 0.66, blue: 0.88), simpleIconSlug: "amazonprime")
    static let hboMax = SubscriptionService(id: "hbomax", name: "HBO Max", brandColor: Color(red: 0.40, green: 0.20, blue: 0.85), simpleIconSlug: "hbomax")
    static let youtubePremium = SubscriptionService(id: "youtube", name: "YouTube Premium", brandColor: Color(red: 1.00, green: 0.00, blue: 0.00), simpleIconSlug: "youtube")
}

// Ciclo de cobrança da assinatura
enum BillingCycle: String {
    case mensal = "Mensal"
    case anual = "Anual"

    var description: String { "Assinatura \(rawValue)" }
}

// Um pagamento já realizado (item do histórico)
struct PaymentRecord: Identifiable, Hashable {
    let id = UUID()
    let service: SubscriptionService
    let cycle: BillingCycle
    let amount: Double
    let date: Date
}

// Total gasto por serviço (dados do gráfico de anel)
struct ServiceTotal: Identifiable {
    let service: SubscriptionService
    let total: Double

    var id: String { service.id }
}

// Total gasto por mês (dados do gráfico de barras)
struct MonthTotal: Identifiable {
    let month: Date
    let total: Double

    var id: Date { month }
}
