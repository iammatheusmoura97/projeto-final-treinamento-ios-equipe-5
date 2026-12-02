import SwiftUI

struct HomeBrandHeaderView: View {
    var body: some View {
        HStack(spacing: 9) {
            Image(systemName: "gauge.with.needle.fill")
                .font(.title3.weight(.semibold))
                .foregroundStyle(.primary)
                .accessibilityHidden(true)

            Text("AssinaHub")
                .font(.system(.title3, design: .rounded, weight: .bold))
                .foregroundStyle(.primary)
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }
}

#Preview("Brand Header") {
    HomeBrandHeaderView()
        .padding()
}
