import SwiftUI

struct ValueAndPeriodicityView: View {
    
    @State private var amount: Decimal = 0
    @State private var showAmountError = false
    
    @State private var periodicity = "Mensalmente"
    @State private var viewModel = SubscriptionViewModel(service: BrandService())
    
    @State private var selectedBrand: Brand
    @State private var showBrandSheet = false
    
    @State private var listPeriodicity: [String] = [
        "Diariarimente", "Semanalmente", "Mensalmente", "Anualmente"
    ]
    
    init(itemBrand: Brand) {
        _selectedBrand = State(wrappedValue: itemBrand)
    }
    
    var body: some View {
        Form {
            Section("Assinatura") {
                HStack(spacing: 12) {
                    Image(selectedBrand.iconName)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 20, height: 28)
                    Text(selectedBrand.name)
                        .font(.body)
                    Spacer()
                    Button("Editar") {
                        showBrandSheet = true
                    }
                    .font(.subheadline)
                    .buttonStyle(.borderless)
                }

            }
                     
            Section("Valor") {
                TextField("Valor", value: $amount, format: .currency(code: "BRL"))
                    .keyboardType(.decimalPad)
                    .onChange(of: amount) { _, newValue in
                        if newValue > 0 { showAmountError = false }
                    }
                if showAmountError {
                    Text("Informe um valor")
                        .font(.caption)
                        .foregroundStyle(.red)
                }
            }
            
            Picker("Periodicidade", selection: $periodicity) {
                ForEach(listPeriodicity, id: \.self) { itemPeriodicity in
                    Text(itemPeriodicity).tag(itemPeriodicity)
                }
            }
            .pickerStyle(.inline)
        }
        .safeAreaInset(edge: .bottom) {
            HStack(spacing: 12) {
                Button {
                    if amount <= 0 {
                        showAmountError = true
                        return
                    }
                    guard !periodicity.isEmpty else { return }
                } label: {
                    Text("Salvar agora")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .foregroundStyle(.blue)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(.blue, lineWidth: 1)
                        )
                }
                .buttonStyle(.plain)
                
                
                NavigationLink {
                    AdditionalInfoView(brand: selectedBrand, amount: amount, periodicity: periodicity)
                } label: {
                    Text("Continuar")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(.blue)
                        .foregroundStyle(.white)
                        .cornerRadius(12)
                }
                .buttonStyle(.plain)
                .disabled(amount <= 0 || periodicity.isEmpty)
                .opacity((amount <= 0 || periodicity.isEmpty) ? 0.5 : 1)

                
            }
            .padding(.horizontal)
        }
        .navigationTitle("Nova assinatura")
        .sheet(isPresented: $showBrandSheet) {
            NavigationStack {
                BrandGridView(
                    brands: viewModel.listBrand,
                    isLoading: viewModel.isLoading,
                    errorMessage: viewModel.errorMessage
                ) { itemBrand in
                    selectedBrand = itemBrand
                    showBrandSheet = false
                }
                .padding(.horizontal)
                .navigationTitle("Escolher marca")
                .navigationBarTitleDisplayMode(.inline)
                .task {
                    await viewModel.loadBrands()
                }
            }
        }
    }
}
