import SwiftUI

struct SubscriptionBrandBadge: View {
    @Environment(AppTheme.self) private var theme

    let brand: SubscriptionBrand
    var size: CGFloat = 42

    var body: some View {
        ZStack {
            Circle()
                .fill(brand.badgeBackgroundColor(in: theme))

            if let monogram = brand.monogram {
                Text(monogram)
                    .font(.system(size: size * 0.54, weight: .black, design: .rounded))
                    .foregroundStyle(brand.foregroundColor(in: theme))
            } else {
                Image(systemName: brand.symbolName)
                    .font(.system(size: size * 0.44, weight: .semibold))
                    .foregroundStyle(brand.foregroundColor(in: theme))
            }
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

#Preview("Marcas") {
    HStack(spacing: 12) {
        SubscriptionBrandBadge(brand: .spotify)
        SubscriptionBrandBadge(brand: .netflix)
        SubscriptionBrandBadge(brand: .icloud)
        SubscriptionBrandBadge(brand: .figma)
        SubscriptionBrandBadge(brand: .youtube)
        SubscriptionBrandBadge(brand: .generic(symbol: "star.fill", tintHex: 0xF59E0B))
    }
    .padding()
    .environment(AppTheme.preview)
}
