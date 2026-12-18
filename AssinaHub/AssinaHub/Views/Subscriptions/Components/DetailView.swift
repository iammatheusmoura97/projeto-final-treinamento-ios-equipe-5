import SwiftUI

struct DetailView: View {

    @Environment(AppTheme.self) private var theme
    @Environment(\.dismiss) private var dismiss
    
    @State private var showEdit = false

    let subscription: Subscription
    let subscriptionService: any SubscriptionServicing
    let onSaved: () -> Void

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
                                title: "Método de cobrança",
                                value: subscription.billingCycle.title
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
            .navigationTitle("Detalhes da Assinatura")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Button {
                            showEdit = true
                        } label: {
                            Label("Editar assinatura", systemImage: "pencil")
                        }

                        Button {
                            dismiss()
                        } label: {
                            Label("Fechar detalhes", systemImage: "xmark")
                        }
                    } label: {
                        Image(systemName: "ellipsis")
                    }
                    .accessibilityLabel("Mais opções")
                }
            }
            .navigationDestination(isPresented: $showEdit) {
                ValueAndPeriodicityView(
                    itemBrand: subscription.brand.toBrand(
                        name: subscription.name
                    ),
                    subscription: subscription,
                    subscriptionService: subscriptionService,
                    onSaved: {
                        onSaved()
                        dismiss()
                    }
                )
            }
        }
        .presentationDetents([.height(800), .large])
        .presentationDragIndicator(.visible)
    }
}
