import SwiftUI

struct FilterButtonView: View {

    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {

        Button(action: action) {

            Text(title)
                .font(.subheadline.weight(.medium))
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(
                    isSelected ? Color.primary : Color.clear
                )
                .foregroundStyle(
                    isSelected
                    ? Color(.systemBackground)
                    : Color.secondary
                )
                .clipShape(Capsule())
        }
    }
}

