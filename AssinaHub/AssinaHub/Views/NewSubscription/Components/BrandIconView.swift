import SwiftUI
import UIKit

/// Mostra a imagem da marca; se não houver asset, usa o SF Symbol com a cor da marca.
struct BrandIconView: View {
    
    let brand: Brand
    
    var body: some View {
        if UIImage(named: brand.iconName) != nil {
            Image(brand.iconName)
                .resizable()
                .scaledToFit()
        } else {
            Image(systemName: brand.symbol ?? "creditcard.fill")
                .resizable()
                .scaledToFit()
                .foregroundStyle(Self.color(fromHex: brand.color))
        }
    }
    
    private static func color(fromHex hex: String) -> Color {
        let cleaned = hex.trimmingCharacters(in: CharacterSet(charactersIn: "#"))
        let value = Int(cleaned, radix: 16) ?? 0x6366F1
        return Color(
            red: Double((value >> 16) & 0xFF) / 255,
            green: Double((value >> 8) & 0xFF) / 255,
            blue: Double(value & 0xFF) / 255
        )
    }
}
