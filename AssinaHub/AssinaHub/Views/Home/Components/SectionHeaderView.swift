import SwiftUI

struct SectionHeaderView: View {
    let title: String
    let actionTitle: String
    let onAction: () -> Void

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title)
                .font(.title3.weight(.semibold))
                .foregroundStyle(.primary)
                .accessibilityAddTraits(.isHeader)

            Spacer()

            Button(actionTitle, action: onAction)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.primary)
        }
    }
}

#Preview("Section Header") {
    SectionHeaderView(title: "Próximas Renovações", actionTitle: "Ver tudo") {}
        .padding()
}
