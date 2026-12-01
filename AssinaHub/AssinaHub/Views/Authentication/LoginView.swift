import AuthenticationServices
import SwiftUI

@MainActor
struct LoginView: View {
    let useMockLogin: Bool

    @Environment(AuthenticationService.self) private var authentication
    @Environment(\.colorScheme) private var colorScheme
    @State private var viewModel = LoginViewModel()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                header

                if useMockLogin {
                    mockForm
                } else {
                    applePlaceholder
                }
            }
            .padding(24)
            .padding(.top, 24)
            .frame(maxWidth: 480)
            .frame(maxWidth: .infinity)
        }
        .background(AppTheme.background.ignoresSafeArea())
    }

    private var header: some View {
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
    }

    private var mockForm: some View {
        VStack(alignment: .leading, spacing: 16) {
            TextField("E-mail", text: $viewModel.email)
                .keyboardType(.emailAddress)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .accessibilityLabel("E-mail")
                .padding(14)
                .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: 14))

            SecureField("Senha", text: $viewModel.password)
                .accessibilityLabel("Senha")
                .padding(14)
                .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: 14))

            Button {
                Task {
                    await viewModel.signIn(using: authentication)
                }
            } label: {
                Text(viewModel.isSigningIn ? "Entrando…" : "Entrar")
                    .frame(maxWidth: .infinity, minHeight: 44)
            }
            .buttonStyle(.borderedProminent)
            .disabled(!viewModel.canSignIn)

            if let errorMessage = viewModel.errorMessage {
                Label(errorMessage, systemImage: "exclamationmark.circle")
                    .font(.footnote)
                    .foregroundStyle(.red)
            }

            Text("Modo demonstração")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
    }

    private var applePlaceholder: some View {
        VStack(alignment: .leading, spacing: 12) {
            SignInWithAppleButton(
                .continue,
                onRequest: { _ in },
                onCompletion: { _ in }
            )
            .signInWithAppleButtonStyle(colorScheme == .dark ? .white : .black)
            .frame(height: 50)
            .disabled(true)

            Text("Em breve: login com sua conta Apple.")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
    }
}
