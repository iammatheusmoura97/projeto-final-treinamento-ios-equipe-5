import SwiftUI

struct AppearEffectModifier: ViewModifier {
    let isVisible: Bool
    var delay: Double = 0
    var offsetY: CGFloat = 20

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .opacity(isVisible ? 1 : 0)
            // Com Reduzir Movimento ativo, apenas faz fade
            .offset(y: isVisible || reduceMotion ? 0 : offsetY)
            .animation(
                .spring(duration: 0.55, bounce: 0.25).delay(reduceMotion ? 0 : delay),
                value: isVisible
            )
    }
}

extension View {
    func appearEffect(_ isVisible: Bool, delay: Double = 0, offsetY: CGFloat = 20) -> some View {
        modifier(AppearEffectModifier(isVisible: isVisible, delay: delay, offsetY: offsetY))
    }
}
