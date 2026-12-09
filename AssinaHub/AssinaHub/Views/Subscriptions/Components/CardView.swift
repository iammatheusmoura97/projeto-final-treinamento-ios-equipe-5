import SwiftUI

struct CardView: View {

    @Environment(AppTheme.self) private var theme

    let subscription: Subscription
    let onToggle: () -> Void

    var body: some View {

        HStack(spacing: 16) {

            ZStack {

                Circle()
                    .fill(
                        subscription.brand.badgeBackgroundColor(in: theme)
                    )
                    .frame(width: 56, height: 56)

                if let monogram = subscription.brand.monogram {

                    Text(monogram)
                        .font(.title2.bold())
                        .foregroundStyle(
                            subscription.brand.foregroundColor(in: theme)
                        )

                } else {

                    Image(systemName: subscription.brand.symbolName)
                        .font(.title2)
                        .foregroundStyle(
                            subscription.brand.foregroundColor(in: theme)
                        )
                }
            }

            VStack(alignment: .leading, spacing: 10) {

                HStack(alignment: .center) {

                    Text(subscription.name)
                        .font(.headline)

                    Text(subscription.planName)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(
                            subscription.brand.foregroundColor(in: theme)
                        )
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(
                            subscription.brand.badgeBackgroundColor(in: theme),
                            in: Capsule()
                        )

                    Spacer()

                    Toggle(
                        "",
                        isOn: Binding(
                            get: {
                                subscription.isActive
                            },
                            set: { _ in
                                onToggle()
                            }
                        )
                    )
                    .labelsHidden()
                }

                HStack(spacing: 4) {

                    Text("\(AppFormatters.currency(subscription.price))")
                        .font(.subheadline.weight(.semibold))

                    Text("•")
                        .foregroundStyle(theme.homeSecondaryText)

                    Text(AppFormatters.dueDateLabel(subscription.dueDate))
                        .foregroundStyle(theme.homeSecondaryText)
                }
                .font(.caption)
            }
        }
        .padding()
        .background(
            theme.homeCardBackground,
            in: RoundedRectangle(
                cornerRadius: theme.cornerRadius,
                style: .continuous
            )
        )
        .overlay {
            RoundedRectangle(
                cornerRadius: theme.cornerRadius,
                style: .continuous
            )
            .strokeBorder(
                theme.homeCardBorder,
                lineWidth: 1
            )
        }
    }
}

