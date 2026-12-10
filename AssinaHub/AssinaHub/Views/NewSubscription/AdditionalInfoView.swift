
import SwiftUI

struct AdditionalInfoView: View {
    
    let brand: Brand
    let amount: Decimal
    let periodicity: String
    
    @Environment(\.dismiss) private var dismiss
    
    // TODO -  Campo que vai servir como tags, campo opcional
    @State private var category: String = ""
    
    // Campo opcional
    @State private var paymentMethod: String = ""
    
    // o default vai ser no mesmo dia
//    @State private var remindMe: RemindMe = RemindMe(name: "Mesmo dia", qtdDays: 0)
    
    // TODO - Para salvar a recorrencia de notificações, calcular a data a partir do dia que salvou o lembrete com base na periodicidade que foi selecionada, exceto a opção diariamento, porque a cobrança vai ser diaria, então vai avisar no mesmo dia
//    @State private var listRemindMe: [RemindMe] = [
//        RemindMe(name: "Mesmo dia", qtdDays: 0),
//        RemindMe(name: "1 dia antes", qtdDays: 1),
//        RemindMe(name: "2 dias antes", qtdDays: 2),
//        RemindMe(name: "1 semana antes", qtdDays: 7),
//    ]
    
    var body: some View {
        Form {
            Section("Assinatura") {
                HStack(spacing: 12) {
                    Image(brand.iconName)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 20, height: 28)
                    VStack(alignment: .leading) {
                        Text(brand.name)
                            .font(.body)
                        Text("\(amount.formatted(.currency(code: "BRL"))) · \(periodicity)")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    Button("Editar") {
                        dismiss()
                    }
                    .font(.subheadline)
                }
            }
            
//            Picker("Lembre-me", selection: $remindMe) {
//                ForEach(listRemindMe, id: \.self) { itemRemindMe in
//                    Text(itemRemindMe.name)
//                        .tag(itemRemindMe.name)
//                }
//            }
//            .pickerStyle(.inline)
            
            // TODO - Inserir icone de cartão de credito
            Section("Método de pagamento (opcional)") {
                TextField("Método de pagamento", text: $paymentMethod)
            }
            
            // TODO - Inserir icone de TAG
            Section("Categoria (opcional)") {
                TextField("Categoria", text: $category)
            }
            
            // TODO - Criar o serviço post subscription
        }
        .safeAreaInset(edge: .bottom) {
            Button {

            } label: {
                Text("Salvar assinatura")
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(.blue)
                    .foregroundStyle(.white)
                    .cornerRadius(12)
            }
            .buttonStyle(.plain)
            .padding(.horizontal)

        }
        .navigationTitle("Nova assinatura")
    }
}

#Preview {
    AdditionalInfoView(
        brand: Brand(name: "Netflix", iconName: "netflix-logo", color: "#E50914"),
        amount: 39.90,
        periodicity: "Mensal"
    )
}
