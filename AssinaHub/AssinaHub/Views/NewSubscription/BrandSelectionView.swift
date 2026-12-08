
import SwiftUI

struct BrandSelectionView: View {
    
    @State private var viewModel = SubscriptionViewModel(service: BrandService())
    @State private var selectedBrand: Brand?
    
    var body: some View {
        NavigationStack {
            VStack(alignment: .leading) {
                if viewModel.errorMessage == nil {
                    Text("O que você está pagando?")
                        .font(.title2)
                        .bold()
                    
                    Text("Escolha um serviço")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                
                BrandGridView(
                    brands: viewModel.listBrand,
                    isLoading: viewModel.isLoading,
                    errorMessage: viewModel.errorMessage
                ) { itemBrand in
                    selectedBrand = itemBrand
                }
                .navigationDestination(item: $selectedBrand) { itemBrand in
                    ValueAndPeriodicityView(itemBrand: itemBrand)
                }
                
            }
            .task {
                await viewModel.loadBrands()
            }
            .padding(.horizontal)
            
        }
    }
}

#Preview {
    BrandSelectionView()
}
