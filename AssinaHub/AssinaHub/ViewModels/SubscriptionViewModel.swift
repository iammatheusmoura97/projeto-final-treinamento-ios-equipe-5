import Foundation
import Observation

@MainActor
@Observable
class SubscriptionViewModel {
    
    var listBrand: [Brand] = []
    var isLoading = false
    var errorMessage: String?
    
    private var service: BrandService?
    
    init(service: BrandService? = nil) {
        self.service = service
    }
    
    /// Define o serviço quando ele depende de dados do ambiente (ex.: token de autenticação).
    func configure(service: BrandService) {
        self.service = service
    }
    
//    https://svgl.app/?search=disney
    func loadBrands() async {
        guard let service else { return }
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
