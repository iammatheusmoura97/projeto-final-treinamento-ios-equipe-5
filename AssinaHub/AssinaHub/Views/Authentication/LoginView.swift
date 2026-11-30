import SwiftUI

struct LoginView: View {
    @Environment(AuthenticationService.self) private var authentication

    @State private var email = ""
    @State private var password = ""
    @State private var isSigningIn = false
    @State private var errorMessage: String?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                VStack(alignment: .leading, spacing: 12) {
                    Image(systemName: "creditcard.fill")
                        .font(.title2)
                        .foregroundStyle(Color.accentColor)
                        .padding(16)
                        .background(
                            Color.accentColor.opacity(0.14),
                            in: RoundedRectangle(cornerRadius: 16)
                        )
                        .accessibilityHidden(true)

                    Text("AssinaHub")
                        .font(.largeTitle.bold())

                    Text("Organize suas assinaturas e saiba o que vence a seguir.")
                        .foregroundStyle(.secondary)
                }

                VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("E-mail").font(.subheadline.weight(.semibold))
                        TextField("Seu e-mail", text: $email)
                            .accessibilityLabel("E-mail")
                            .keyboardType(.emailAddress)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .padding(14)
                            .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: 14))
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Senha").font(.subheadline.weight(.semibold))
                        SecureField("Sua senha", text: $password)
                            .accessibilityLabel("Senha")
                            .padding(14)
                            .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: 14))
                    }

                    Button {
                        Task { await signIn() }
                    } label: {
                        Text(isSigningIn ? "Entrando…" : "Entrar")
                            .frame(maxWidth: .infinity, minHeight: 44)
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(email.isEmpty || password.isEmpty || isSigningIn)

                    if let errorMessage {
                        Label(errorMessage, systemImage: "exclamationmark.circle")
                            .font(.footnote)
                            .foregroundStyle(.red)
                    }

                    Text("Modo demonstração")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .padding(24)
            .padding(.top, 24)
            .frame(maxWidth: 480)
            .frame(maxWidth: .infinity)
        }
        .background(AppTheme.background.ignoresSafeArea())
    }

    private func signIn() async {
        guard !isSigningIn else { return }
        isSigningIn = true
        errorMessage = nil
        defer { isSigningIn = false }

        do {
            try await authentication.signIn(email: email, password: password)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
