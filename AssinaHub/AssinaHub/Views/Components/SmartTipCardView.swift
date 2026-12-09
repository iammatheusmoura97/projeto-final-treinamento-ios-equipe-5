import SwiftUI

struct SmartTipCardView: View {
    @Environment(AppTheme.self) private var theme

    let title: String
    let message: String
    var systemImage: String = "lightbulb.max"
    var iconBackgroundColor: Color? = nil
    var isVisible: Bool = true
    var onTap: (() -> Void)? = nil

    var body: some View {
        if let onTap {
            Button(action: onTap) {
                cardContent(showsChevron: true)
            }
            .buttonStyle(PressableButtonStyle())
        } else {
            cardContent(showsChevron: false)
        }
    }

    private func cardContent(showsChevron: Bool) -> some View {
        HStack(spacing: 16) {
            Image(systemName: systemImage)
                .symbolEffect(.bounce, options: .speed(0.8), value: isVisible)
                .font(.title2)
                .foregroundStyle(.white)
                .frame(width: 52, height: 52)
                .background(
                    iconBackgroundColor ?? theme.chartEntertainment,
                    in: RoundedRectangle(cornerRadius: 12, style: .continuous)
                )

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline.weight(.semibold))
                    .foregroundStyle(.primary)
                Text(message)
                    .font(.caption)
                    .foregroundStyle(theme.homeSecondaryText)
                    .multilineTextAlignment(.leading)
            }

            Spacer()

            if showsChevron {
                Image(systemName: "chevron.right")
                    .foregroundStyle(theme.homeSecondaryText)
            }
        }
        .surfaceCard()
    }
}

extension SmartTipCardView {
    init(
        tip: SmartTip,
        systemImage: String = "lightbulb.max",
        iconBackgroundColor: Color? = nil,
        isVisible: Bool = true,
        onTap: (() -> Void)? = nil
    ) {
        self.init(
            title: tip.title,
            message: tip.message,
            systemImage: systemImage,
            iconBackgroundColor: iconBackgroundColor,
            isVisible: isVisible,
            onTap: onTap
        )
    }
}

#Preview("Dica interativa") {
    let theme = AppTheme.preview

    SmartTipCardView(
        tip: SmartTip(
            title: "Dica inteligente",
            message: "Netflix renova em 3 dias por R$ 59,90. Cancele antes disso se não estiver usando."
        ),
        onTap: {}
    )
    .padding()
    .background(theme.homeBackgroundGradient)
    .environment(theme)
}
