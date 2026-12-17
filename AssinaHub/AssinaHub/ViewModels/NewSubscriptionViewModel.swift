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
    var category: Category = .other
    var paymentMethod = ""
    var remindMe: RemindMe = RemindMe.presets[0]

    var isSaving = false
    var errorMessage: String?

    private var service: NewSubscriptionService?
    private var subscriptionService: (any SubscriptionServicing)?
    
    private(set) var editingSubscription: Subscription?

    init(brand: Brand, subscription: Subscription? = nil, service: NewSubscriptionService? = nil) {
        self.brand = brand
        self.service = service
        self.editingSubscription = subscription

        if let subscription {
            self.planName = subscription.planName
            self.amount = subscription.price
            self.dueDate = subscription.dueDate
            self.periodicity = subscription.billingCycle == .yearly
                ? "Anualmente"
                : "Mensalmente"
            self.category = SubscriptionCategory(
                rawValue: subscription.category.rawValue
            ) ?? .other
        }
    }

    func configure(service: NewSubscriptionService) {
        self.service = service
    }
    func configure(subscriptionService: any SubscriptionServicing) {
        self.subscriptionService = subscriptionService
    }

    var isValid: Bool {
        amount > 0 && !periodicity.isEmpty
    }

    /// Salva o rascunho. Retorna `true` em caso de sucesso.
    func save() async -> Bool {
        guard isValid, !isSaving else { return false}
        isSaving = true
        errorMessage = nil
        defer { isSaving = false }

        let trimmedPlan = planName.trimmingCharacters(in: .whitespacesAndNewlines)
        
        let finalPlan = trimmedPlan.isEmpty ? "Padrão" : trimmedPlan
        
        do{
            if let editingSubscription {
                
                guard let subscriptionService else {
                    throw APIError.invalidResponse
                }
                
                let updatedSubscription = Subscription(
                    id: editingSubscription.id,
                    name: brand.name,
                    planName: finalPlan,
                    price: amount,
                    dueDate: dueDate,
                    category: Category(rawValue: category.rawValue) ?? .other,
                    brand: editingSubscription.brand,
                    billingCycle: periodicity == "Anualmente"
                    ? .yearly
                    : .monthly,
                    isActive: editingSubscription.isActive
                )
                
                _ = try await subscriptionService.updateSubscription(
                    id: editingSubscription.id,
                    subscription: updatedSubscription
                )
            } else {
                
                guard let service else {
                    throw APIError.invalidResponse
                }
                // paymentMethod e remindMe ainda não existem no backend; ficam só no rascunho.
                let payload = NewSubscriptionPayload(
                    name: brand.name,
                    planName: finalPlan,
                    price: amount,
                    dueDate: dueDate,
                    category: category.rawValue,
                    brand: BrandPayload(brand: brand),
                    billingCycle: periodicity == "Anualmente" ? "yearly" : "monthly"
                )

                try await service.create(payload)
            }
            return true
            
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }
}
