import SwiftUI

struct BrandCardView: View {
    
    let itemBrand: Brand
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack {
                Image(itemBrand.iconName)
                    .resizable()
                    .scaledToFit()
                    .frame(height: 50)
                
                Text(itemBrand.name)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundStyle(.primary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .padding()
            .frame(maxWidth: .infinity, minHeight: 100)
            .background(Color(.white))
            .cornerRadius(12)
            .overlay {
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.gray.opacity(0.3), lineWidth: 2)
            }
        }
        .buttonStyle(.plain)
    }
}
