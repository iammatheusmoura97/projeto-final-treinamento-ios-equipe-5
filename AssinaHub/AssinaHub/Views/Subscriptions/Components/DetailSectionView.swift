import SwiftUI

struct DetailSectionView<Content: View>: View {

    @Environment(AppTheme.self) private var theme

    @ViewBuilder
    let content: Content

    var body: some View {

        VStack(alignment: .leading, spacing: 12) {

            content
        }
        .padding()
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
