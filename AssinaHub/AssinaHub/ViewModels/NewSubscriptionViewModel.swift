import Foundation
import Observation

/// Rascunho compartilhado entre as etapas do cadastro de assinatura.
@MainActor
@Observable
final class NewSubscriptionViewModel {

    static let periodicities = ["Mensalmente", "Anualmente"]

    var brand: Brand
    var amount: Decimal = 0
    var periodicity = "Mensalmente"
    var dueDate: Date = .now
    var planName = ""
    var category: SubscriptionCategory = .other
    var paymentMethod = ""
    var remindMe: RemindMe = RemindMe.presets[0]

    var isSaving = false
    var errorMessage: String?

    private var service: NewSubscriptionService?

    init(brand: Brand, service: NewSubscriptionService? = nil) {
        self.brand = brand
        self.service = service
    }

    func configure(service: NewSubscriptionService) {
        self.service = service
    }

    var isValid: Bool {
        amount > 0 && !periodicity.isEmpty
    }

    /// Salva o rascunho. Retorna `true` em caso de sucesso.
    func save() async -> Bool {
        guard isValid, let service else { return false }
        isSaving = true
        errorMessage = nil
        defer { isSaving = false }

        let trimmedPlan = planName.trimmingCharacters(in: .whitespacesAndNewlines)

        // paymentMethod e remindMe ainda não existem no backend; ficam só no rascunho.
        let payload = NewSubscriptionPayload(
            name: brand.name,
            planName: trimmedPlan.isEmpty ? "Padrão" : trimmedPlan,
            price: amount,
            dueDate: dueDate,
            category: category.rawValue,
            brand: BrandPayload(brand: brand),
            billingCycle: periodicity == "Anualmente" ? "yearly" : "monthly"
        )

        do {
            try await service.create(payload)
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }
}
