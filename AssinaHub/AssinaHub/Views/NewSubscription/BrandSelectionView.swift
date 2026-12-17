import SwiftUI

struct BrandSelectionView: View {
    
    @Environment(AuthenticationService.self) private var authentication
    @Environment(AppTheme.self) private var theme
    @State private var viewModel = SubscriptionViewModel()
    @State private var selectedBrand: Brand?
    
    var body: some View {
        VStack(alignment: .leading) {
            if viewModel.errorMessage == nil {
                Text("O que você está pagando?")
                    .font(.title2)
                    .bold()
                
                Text("Escolha um serviço")
                    .font(.subheadline)
                    .foregroundStyle(theme.homeSecondaryText)
            }
            
            BrandGridView(
                brands: viewModel.listBrand,
                isLoading: viewModel.isLoading,
                errorMessage: viewModel.errorMessage
            ) { itemBrand in
                selectedBrand = itemBrand
            }
        }
        .padding(.horizontal)
        .appScreenBackground()
        .navigationDestination(item: $selectedBrand) { itemBrand in
            ValueAndPeriodicityView(itemBrand: itemBrand) {
                selectedBrand = nil
            }
        }
        .task {
            viewModel.configure(service: BrandService(
                tokenProvider: { [authentication] in authentication.accessToken }
            ))
            await viewModel.loadBrands()
        }
    }
}

#Preview {
    NavigationStack {
        BrandSelectionView()
    }
    .environment(AuthenticationService.preview())
    .environment(AppTheme.preview)
}
