import SwiftUI

struct ShareRingView: View {
    let share: Double
    let color: Color
    var size: CGFloat = 40
    var lineWidth: CGFloat = 3
    var isVisible: Bool = true
    var animationDelay: Double = 0.3

    @Environment(AppTheme.self) private var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Preenche a partir de zero quando a tela aparece.
    private var displayedShare: Double { isVisible ? share : 0 }

    var body: some View {
        ZStack {
            Circle()
                .stroke(theme.homeDivider, lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: displayedShare)
                .stroke(color, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
            Text(displayedShare, format: .percent.precision(.fractionLength(0)))
                .font(.caption2)
                .foregroundStyle(theme.homeSecondaryText)
                .contentTransition(.numericText(value: displayedShare))
        }
        .frame(width: size, height: size)
        .animation(reduceMotion ? nil : .smooth(duration: 0.8).delay(animationDelay), value: isVisible)
    }
}

#Preview("Anel de porcentagem") {
    let theme = AppTheme.preview

    HStack(spacing: 16) {
        ShareRingView(share: 0.56, color: theme.chartEntertainment)
        ShareRingView(share: 0.29, color: theme.chartProductivity)
        ShareRingView(share: 0.15, color: theme.chartOther)
    }
    .padding()
    .background(theme.homeBackgroundGradient)
    .environment(theme)
}
