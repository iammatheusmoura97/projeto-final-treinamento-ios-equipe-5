import SwiftUI

struct BrandGridView: View {
    
    let brands: [Brand]
    var isLoading = false
    var errorMessage: String?
    let onSelect: (Brand) -> Void
    
    private let columns = [
        GridItem(.adaptive(minimum: 125), spacing: 10)
    ]
    
    var body: some View {
        ScrollView(.vertical) {
            if isLoading {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if let message = errorMessage {
                ContentUnavailableView("Algo deu errado", systemImage: "wifi.exclamationmark",
                                       description: Text(message))
            } else {
                LazyVGrid(columns: columns) {
                    ForEach(brands) { itemBrand in
                        BrandCardView(itemBrand: itemBrand) {
                            onSelect(itemBrand)
                        }
                    }
                }
            }
        }
    }
}
