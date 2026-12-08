import Foundation


struct Subscription: Codable, Identifiable {
    
    var id: UUID = UUID()
    var price: Double
    var frequency: String
    var category: String
    var status: String
    var paymentMethod: String
    var paymentDate: String
    var billingFrequency: String
    var brandSelected: Brand
}
