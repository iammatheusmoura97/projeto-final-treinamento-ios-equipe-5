import SwiftUI

struct SubscriptionHeaderView: View {

    @Environment(AppTheme.self) private var theme

    let totalSubscriptions: Int

    var body: some View {

        HStack(alignment: .top) {

            VStack(alignment: .leading, spacing: 6) {

                Text("Assinaturas")
                    .font(.largeTitle.weight(.bold))

                Text("\(totalSubscriptions) assinaturas cadastradas")
                    .font(.subheadline)
                    .foregroundStyle(theme.homeSecondaryText)
            }

            Spacer()

            NavigationLink {

                ContentUnavailableView(
                    "Em desenvolvimento",
                    systemImage: "plus"
                )

            } label: {

                Image(systemName: "plus")
                    .font(.headline)
                    .frame(width: 40, height: 40)
                    .background(
                        theme.homeCardBackground,
                        in: Circle()
                    )
                    .overlay {
                        Circle()
                            .strokeBorder(
                                theme.homeCardBorder,
                                lineWidth: 1
                            )
                    }
            }
        }
    }
}

