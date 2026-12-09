import SwiftUI

struct SubscriptionSearchBarView: View {

    @Environment(AppTheme.self) private var theme

    @Binding var searchText: String

    var body: some View {

        HStack(spacing: 12) {

            Image(systemName: "magnifyingglass")
                .foregroundStyle(theme.homeSecondaryText)

            TextField(
                "Pesquisar assinaturas",
                text: $searchText
            )
        }
        .padding(12)
        .background(
            theme.homeCardBackground,
            in: RoundedRectangle(
                cornerRadius: theme.cornerRadius,
                style: .continuous
            )
        )
        .overlay {
            RoundedRectangle(
                cornerRadius: theme.cornerRadius,
                style: .continuous
            )
            .strokeBorder(
                theme.homeCardBorder,
                lineWidth: 1
            )
        }
    }
}

