import SwiftUI

struct BrandCardView: View {
    
    @Environment(AppTheme.self) private var theme

    let itemBrand: Brand
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack {
                BrandIconView(brand: itemBrand)
                    .frame(height: 50)
                
                Text(itemBrand.name)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundStyle(.primary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .frame(maxWidth: .infinity, minHeight: 68, alignment: .center)
            .surfaceCard(cornerRadius: 12)
        }
        .buttonStyle(.plain)
    }
}
