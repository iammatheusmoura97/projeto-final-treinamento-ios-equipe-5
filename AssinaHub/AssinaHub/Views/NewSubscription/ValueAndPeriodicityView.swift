import SwiftUI

struct ValueAndPeriodicityView: View {
    
    @Environment(AuthenticationService.self) private var authentication
    @Environment(AppTheme.self) private var theme
    @State private var draft: NewSubscriptionViewModel
    @State private var brandsViewModel = SubscriptionViewModel()
    
    @State private var showAmountError = false
    @State private var showBrandSheet = false
    
    let subscription: Subscription?
    private let subscriptionService: (any SubscriptionServicing)?
    
    private let onSaved: () -> Void
    
    init(
        itemBrand: Brand,
        subscription: Subscription? = nil,
        subscriptionService: (any SubscriptionServicing)? = nil,
        onSaved: @escaping () -> Void = {}
    ) {
        self.subscription = subscription
        self.subscriptionService = subscriptionService
        
        _draft = State(
            wrappedValue: NewSubscriptionViewModel(
                brand: itemBrand,
                subscription:subscription
                )
        )
        self.onSaved = onSaved
    }
    
    var body: some View {
        Form {
            Section("Assinatura") {
                HStack(spacing: 12) {
                    BrandIconView(brand: draft.brand)
                        .frame(width: 20, height: 28)
                    Text(draft.brand.name)
                        .font(.body)
                    Spacer()
                    if subscription == nil {
                        Button("Editar") {
                            showBrandSheet = true
                        }
                        .font(.subheadline)
                        .buttonStyle(.borderless)
                    }
                }
                .listRowBackground(theme.homeCardBackground)
            }
            
            Section("Plano") {
                TextField("Plano (ex.: Premium)", text: $draft.planName)
                    .listRowBackground(theme.homeCardBackground)
            }
            
            Section("Valor") {
                TextField("Valor", value: $draft.amount, format: .currency(code: "BRL"))
                    .keyboardType(.decimalPad)
                    .onChange(of: draft.amount) { _, newValue in
                        if newValue > 0 { showAmountError = false }
                    }
                    .listRowBackground(theme.homeCardBackground)
                if showAmountError {
                    Text("Informe um valor")
                        .font(.caption)
                        .foregroundStyle(.red)
                        .listRowBackground(theme.homeCardBackground)
                }
            }
            
            Picker("Periodicidade", selection: $draft.periodicity) {
                ForEach(NewSubscriptionViewModel.periodicities, id: \.self) { item in
                    Text(item).tag(item)
                }
            }
            .pickerStyle(.inline)
            .listRowBackground(theme.homeCardBackground)
            
            Section("Primeiro pagamento") {
                DatePicker(
                    "Primeiro pagamento",
                    selection: $draft.dueDate,
                    displayedComponents: .date
                )
                .listRowBackground(theme.homeCardBackground)
            }
            
            if let errorMessage = draft.errorMessage {
                Section {
                    Text(errorMessage)
                        .font(.caption)
                        .foregroundStyle(.red)
                        .listRowBackground(theme.homeCardBackground)
                }
            }
        }
        .appScreenBackground()
        .safeAreaInset(edge: .bottom) {
            HStack(spacing: 12) {
                NavigationLink {
                    AdditionalInfoView(draft: draft, onSaved: onSaved)
                } label: {
                    Text("Continuar")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.accentColor, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .foregroundStyle(.white)
                }
                .buttonStyle(.plain)
                .disabled(!draft.isValid)
                .opacity(draft.isValid ? 1 : 0.5)
            }
            .padding(.horizontal)
        }
        .navigationTitle(subscription == nil ? "Nova assinatura" : "Editar assinatura")
        .task {
            draft.configure(service: NewSubscriptionService(
                tokenProvider: { [authentication] in
                    try await authentication.firebaseIDToken()
                }
            ))
            if let subscriptionService {
                draft.configure(
                    subscriptionService: subscriptionService
                )
            }
        }
        .sheet(isPresented: $showBrandSheet) {
            NavigationStack {
                BrandGridView(
                    brands: brandsViewModel.listBrand,
                    isLoading: brandsViewModel.isLoading,
                    errorMessage: brandsViewModel.errorMessage
                ) { itemBrand in
                    draft.brand = itemBrand
                    showBrandSheet = false
                }
                .padding(.horizontal)
                .appScreenBackground()
                .navigationTitle("Escolher marca")
                .navigationBarTitleDisplayMode(.inline)
                .task {
                    brandsViewModel.configure(service: BrandService(
                        tokenProvider: { [authentication] in
                            try await authentication.firebaseIDToken()
                        }
                    ))
                    await brandsViewModel.loadBrands()
                }
            }
            .environment(theme)
        }
    }
}

#Preview {
    NavigationStack {
        ValueAndPeriodicityView(
            itemBrand: Brand(name: "Netflix", iconName: "netflix-logo", color: "#E50914")
        )
    }
    .environment(AuthenticationService.preview())
    .environment(AppTheme.preview)
}
