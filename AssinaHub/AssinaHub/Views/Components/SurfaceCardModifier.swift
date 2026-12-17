import SwiftUI

struct SurfaceCardModifier: ViewModifier {
    @Environment(AppTheme.self) private var theme

    var padding: CGFloat = 16
    var cornerRadius: CGFloat?

    func body(content: Content) -> some View {
        let radius = cornerRadius ?? theme.cornerRadius

        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                theme.homeCardBackground,
                in: RoundedRectangle(cornerRadius: radius, style: .continuous)
            )
            .overlay {
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .strokeBorder(theme.homeCardBorder, lineWidth: 1)
            }
    }
}

extension View {
    func surfaceCard(padding: CGFloat = 16, cornerRadius: CGFloat? = nil) -> some View {
        modifier(SurfaceCardModifier(padding: padding, cornerRadius: cornerRadius))
    }
}
