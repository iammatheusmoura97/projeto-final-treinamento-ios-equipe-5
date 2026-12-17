import SwiftUI

struct RemindersSheetView: View {
    @Environment(\.dismiss) private var dismiss

    let reminders: [SubscriptionReminder]

    var body: some View {
        NavigationStack {
            Group {
                if reminders.isEmpty {
                    ContentUnavailableView(
                        "Nenhum lembrete",
                        systemImage: "bell.slash",
                        description: Text("Você não possui assinaturas vencendo nos próximos 7 dias.")
                    )
                } else {
                    List(reminders) { reminder in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(reminder.title)
                                .font(.subheadline.weight(.semibold))
                            Text(reminder.detail)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .padding(.vertical, 2)
                    }
                }
            }
            .navigationTitle("Lembretes")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Fechar") {
                        dismiss()
                    }
                }
            }
        }
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }
}

#Preview("Com lembretes") {
    RemindersSheetView(
        reminders: [
            SubscriptionReminder(
                title: "Netflix (Premium)",
                detail: "R$ 59,90 • Vence em 3 dias",
                daysRemaining: 3
            ),
            SubscriptionReminder(
                title: "Spotify (Individual)",
                detail: "R$ 21,90 • Vence em 1 dia",
                daysRemaining: 1
            )
        ]
    )
}

#Preview("Vazio") {
    RemindersSheetView(reminders: [])
}
