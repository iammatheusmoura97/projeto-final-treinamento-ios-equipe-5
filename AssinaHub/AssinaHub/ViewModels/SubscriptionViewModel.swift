import Foundation
import Observation

@MainActor
@Observable
class SubscriptionViewModel {
    
    var listBrand: [Brand] = []
    var isLoading = false
    var errorMessage: String?
    
    private let service: BrandService
    
    init(service: BrandService) {
        self.service = service
    }
    
//    https://svgl.app/?search=disney
    func loadBrands() async {
        isLoading = true
        errorMessage = nil
        
        do {
            listBrand = try await service.getAllBrands()
        } catch {
            errorMessage = "Não foi possível carregar o serviço"
        }
        
        isLoading = false
    }
}
