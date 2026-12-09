import SwiftUI

struct DetailView: View {

    @Environment(AppTheme.self) private var theme
    @Environment(\.dismiss) private var dismiss

    let subscription: Subscription

    var body: some View {

        NavigationStack {

            ScrollView {

                VStack(alignment: .leading, spacing: 24) {

                    VStack(spacing: 12) {

                        HStack(spacing: 12) {

                            ZStack {

                                Circle()
                                    .fill(
                                        subscription.brand
                                            .badgeBackgroundColor(in: theme)
                                    )
                                    .frame(width: 56, height: 56)

                                if let monogram = subscription.brand.monogram {

                                    Text(monogram)
                                        .font(.title2.bold())
                                        .foregroundStyle(
                                            subscription.brand
                                                .foregroundColor(in: theme)
                                        )

                                } else {

                                    Image(systemName: subscription.brand.symbolName)
                                        .font(.title2)
                                        .foregroundStyle(
                                            subscription.brand
                                                .foregroundColor(in: theme)
                                        )
                                }
                            }

                            Text(subscription.name)
                                .font(.title2.bold())

                            Spacer()
                        }

                        Label(
                            subscription.isActive
                                ? "Assinatura Ativa"
                                : "Assinatura Inativa",
                            systemImage:
                                subscription.isActive
                                    ? "checkmark.circle.fill"
                                    : "pause.circle.fill"
                        )
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(
                            subscription.isActive
                                ? .green
                                : .orange
                        )
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(
                            (
                                subscription.isActive
                                    ? Color.green
                                    : Color.orange
                            ).opacity(0.15),
                            in: Capsule()
                        )
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }

                    Text("Informações")
                        .font(.headline)
                        .foregroundStyle(theme.homeSecondaryText)

                    DetailSectionView {

                        DetailRowView(
                            title: "Plano",
                            value: subscription.planName
                        )

                        Divider()

                        DetailRowView(
                            title: "Categoria",
                            value: subscription.category.title
                        )
                    }

                    Text("Pagamento")
                        .font(.headline)
                        .foregroundStyle(theme.homeSecondaryText)

                    DetailSectionView {

                        DetailRowView(
                            title: "Valor",
                            value: AppFormatters.currency(
                                subscription.price
                            )
                        )

                        Divider()

                        DetailRowView(
                            title: "Vencimento",
                            value: AppFormatters.shortDate(
                                subscription.dueDate
                            )
                        )

                        Divider()

                        DetailRowView(
                            title: "Dias restantes",
                            value: AppFormatters.countdownLabel(
                                days: subscription.daysUntilRenewal()
                            )
                        )
                    }
                }
                .padding(.horizontal)
            }
            .appScreenBackground()
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Fechar") {
                        dismiss()
                    }
                }
            }
        }
    }
}
