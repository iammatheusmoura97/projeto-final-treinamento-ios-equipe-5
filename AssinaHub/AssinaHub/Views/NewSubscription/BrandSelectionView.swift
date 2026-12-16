import SwiftUI

struct BrandSelectionView: View {
    
    @Environment(AuthenticationService.self) private var authentication
    @Environment(AppTheme.self) private var theme
    @Environment(AppRouter.self) private var appRouter
    @Environment(\.dismiss) private var dismiss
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
                appRouter.selectedTab = .subscriptions
                appRouter.router(for: .subscriptions).path.removeAll()
                dismiss()
            }
        }
        .task {
            viewModel.configure(service: BrandService(
                tokenProvider: { [authentication] in
                    try await authentication.firebaseIDToken()
                }
            ))
            await viewModel.loadBrands()
        }
    }
}
