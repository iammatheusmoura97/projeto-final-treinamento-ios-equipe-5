import SwiftUI

struct HomeView: View {
    @Environment(AuthenticationService.self) private var authentication
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var showsReminders = false

    var body: some View {
        GeometryReader { proxy in
            homeContent
                .allowsHitTesting(!showsReminders)
                .accessibilityHidden(showsReminders)
                .overlay(alignment: .trailing) {
                    if showsReminders {
                        remindersPanel(width: min(320, proxy.size.width * 0.85))
                    }
                }
        }
        .background(AppTheme.background.ignoresSafeArea())
        .navigationTitle("Home")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    setRemindersVisible(!showsReminders)
                } label: {
                    Label("Lembretes", systemImage: "bell")
                        .labelStyle(.iconOnly)
                }
            }

            ToolbarSpacer(.fixed, placement: .topBarTrailing)

            ToolbarItem(placement: .topBarTrailing) {
                NavigationLink {
                    ProfileView()
                } label: {
                    ProfileAvatarView(url: authentication.currentUser?.profilePhoto)
                }
                .accessibilityLabel("Meu perfil")
                .disabled(showsReminders)
            }
        }
    }

    private var homeContent: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                Text(authentication.currentUser?.name.map { "Olá, \($0)" } ?? "Olá!")
                    .font(.title2.bold())
                    .accessibilityAddTraits(.isHeader)

                VStack(alignment: .leading, spacing: 8) {
                    Label("Próximos vencimentos", systemImage: "calendar")
                        .font(.headline)
                    Text("Seus próximos pagamentos aparecerão aqui.")
                        .font(.subheadline)
                }
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(20)
                .background(AppTheme.summaryGradient, in: RoundedRectangle(cornerRadius: 20))
            }
            .padding(20)
        }
    }

    private func remindersPanel(width: CGFloat) -> some View {
        ZStack(alignment: .trailing) {
            Color.black.opacity(0.25)
                .onTapGesture { setRemindersVisible(false) }
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Text("Lembretes").font(.headline)
                        .accessibilityAddTraits(.isHeader)
                    Spacer()
                    Button {
                        setRemindersVisible(false)
                    } label: {
                        Label("Fechar", systemImage: "xmark")
                            .labelStyle(.iconOnly)
                            .frame(minWidth: 44, minHeight: 44)
                    }
                }
                Text("Nenhum lembrete por enquanto.")
                    .foregroundStyle(.secondary)
                Spacer()
            }
            .padding(20)
            .frame(width: width)
            .frame(maxHeight: .infinity, alignment: .top)
            .background(AppTheme.surface)
            .accessibilityAddTraits(.isModal)
            .transition(.move(edge: .trailing))
        }
    }

    private func setRemindersVisible(_ visible: Bool) {
        withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.2)) {
            showsReminders = visible
        }
    }
}
