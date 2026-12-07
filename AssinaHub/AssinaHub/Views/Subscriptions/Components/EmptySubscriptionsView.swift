import SwiftUI

struct EmptySubscriptionsView: View {

    var body: some View {

        ContentUnavailableView(
            "Nenhuma assinatura cadastrada",
            systemImage: "creditcard",
            description: Text(
                "Adicione sua primeira assinatura para começar a acompanhar seus gastos."
            )
        )
        .frame(maxWidth: .infinity)
    }
}

