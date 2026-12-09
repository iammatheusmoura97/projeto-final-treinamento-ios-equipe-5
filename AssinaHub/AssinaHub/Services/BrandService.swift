import Foundation

struct BrandService {
    
    private let hostname = URL(string: "http://localhost:3003/")!
    
    func getAllBrands() async throws -> [Brand] {
        let url = hostname.appendingPathComponent("brands")
        
        let (data, response) = try await URLSession.shared.data(from: url)
        
        guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode) else {
            throw URLError(.badServerResponse)
        }
        
        return try JSONDecoder().decode([Brand].self, from: data)
    }
}
