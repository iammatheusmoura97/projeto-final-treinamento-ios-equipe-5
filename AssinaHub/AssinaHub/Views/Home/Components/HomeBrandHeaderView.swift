import SwiftUI

struct HomeBrandHeaderView: View {
    var body: some View {
        HStack(spacing: 9) {
            Image(systemName: "gauge.with.needle.fill")
                .font(.title3.weight(.semibold))
                .accessibilityHidden(true)

            Text("AssinaHub")
                .font(.system(.title3, design: .rounded, weight: .bold))
                .lineLimit(1)
        }
        .foregroundStyle(.primary)
        .fixedSize(horizontal: true, vertical: false)
    }
}