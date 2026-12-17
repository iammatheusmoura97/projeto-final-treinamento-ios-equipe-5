import SwiftUI

struct NoResultsView: View {

    var body: some View {

        ContentUnavailableView(
            "Nenhum resultado encontrado",
            systemImage: "magnifyingglass",
            description: Text(
                "Tente pesquisar por outro nome ou alterar os filtros selecionados."
            )
        )
        .frame(maxWidth: .infinity)
    }
}

