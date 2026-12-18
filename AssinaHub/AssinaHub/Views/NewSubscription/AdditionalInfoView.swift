import SwiftUI

struct AdditionalInfoView: View {
    
    @Bindable var draft: NewSubscriptionViewModel
    let onSaved: () -> Void
    
    @Environment(\.dismiss) private var dismiss
    @Environment(AppTheme.self) private var theme
    
    init(draft: NewSubscriptionViewModel, onSaved: @escaping () -> Void = {}) {
        self.draft = draft
        self.onSaved = onSaved
    }
    
    var body: some View {
        Form {
            Section("Assinatura") {
                HStack(spacing: 12) {
                    BrandIconView(brand: draft.brand)
                        .frame(width: 20, height: 28)
                    VStack(alignment: .leading) {
                        Text(draft.brand.name)
                            .font(.body)
                        Text("\(draft.amount.formatted(.currency(code: "BRL"))) · \(draft.periodicity)")
                            .font(.subheadline)
                            .foregroundStyle(theme.homeSecondaryText)
                    }
                    Spacer()
                    Button("Editar") {
                        dismiss()
                    }
                    .font(.subheadline)
                    .buttonStyle(.borderless)
                }
                .listRowBackground(theme.homeCardBackground)
            }
            
            // TODO - Inserir icone de cartão de credito
            Section("Método de pagamento (opcional)") {
                TextField("Método de pagamento", text: $draft.paymentMethod)
                    .listRowBackground(theme.homeCardBackground)
            }
            
            Section("Categoria") {
                Picker("Categoria", selection: $draft.category) {
                    ForEach(Category.allCases) { item in
                        Text(item.title).tag(item)
                    }
                }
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
        .safeAreaInset(edge: .bottom) {
            Button {
                Task {
                    if await draft.save() { onSaved() }
                }
            } label: {
                Group {
                    if draft.isSaving {
                        ProgressView().tint(.white)
                    } else {
                        Text(draft.editingSubscription == nil
                             ? "Salvar assinatura"
                             : "Salvar alterações"
                        )
                    }
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.accentColor, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                .foregroundStyle(.white)
            }
            .buttonStyle(.plain)
            .disabled(draft.isSaving || !draft.isValid)
            .padding(.horizontal)
        }
        .appScreenBackground()
        .navigationTitle(draft.editingSubscription == nil ? "Nova assinatura" : "Editar assinatura")
    }
}

#Preview {
    NavigationStack {
        AdditionalInfoView(
            draft: NewSubscriptionViewModel(
                brand: Brand(name: "Netflix", iconName: "netflix-logo", color: "#E50914")
            )
        )
    }
    .environment(AppTheme.preview)
}
