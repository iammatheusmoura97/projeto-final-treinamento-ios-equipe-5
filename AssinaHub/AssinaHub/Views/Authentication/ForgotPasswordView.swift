import SwiftUI
import FirebaseAuth

struct ForgotPasswordView: View {

    @Environment(\.dismiss) private var dismiss

    @State private var email = ""
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var emailSent = false

    private var canSubmit: Bool {
        email.contains("@") &&
        !email.isEmpty &&
        !isLoading
    }

    var body: some View {
        ScrollView {

            VStack(alignment: .leading, spacing: 32) {

                header

                if emailSent {
                    successContent
                } else {
                    recoveryForm
                }
            }
            .frame(maxWidth: 480)
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 24)
            .padding(.vertical, 32)
        }
        .scrollDismissesKeyboard(.interactively)
        .appScreenBackground()
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - Header

    private var header: some View {
        VStack(alignment: .leading, spacing: 16) {

            Image(systemName: "lock.rotation")
                .font(.system(size: 28))
                .foregroundStyle(.tint)
                .frame(width: 64, height: 64)
                .background(
                    Color.accentColor.opacity(0.12),
                    in: RoundedRectangle(
                        cornerRadius: 16
                    )
                )

            VStack(alignment: .leading, spacing: 8) {

                Text("Esqueceu sua senha?")
                    .font(.system(
                        size: 32,
                        weight: .bold,
                        design: .rounded
                    ))

                Text(
                    "Informe seu e-mail para receber as instruções de recuperação."
                )
                .font(.body)
                .foregroundStyle(.secondary)
            }
        }
    }

    // MARK: - Form

    private var recoveryForm: some View {
        VStack(spacing: 24) {

            AuthTextField(
                title: "E-mail",
                placeholder: "seu@email.com",
                icon: "envelope",
                text: $email,
                keyboardType: .emailAddress,
                contentType: .emailAddress
            )

            if let errorMessage {
                Label(
                    errorMessage,
                    systemImage: "exclamationmark.circle.fill"
                )
                .font(.footnote)
                .foregroundStyle(.red)
                .frame(
                    maxWidth: .infinity,
                    alignment: .leading
                )
            }

            Button {
                Task {
                    await sendRecoveryEmail()
                }
            } label: {

                HStack(spacing: 8) {

                    if isLoading {
                        ProgressView()
                            .tint(.white)
                    }

                    Text(
                        isLoading
                            ? "Enviando..."
                            : "Enviar e-mail"
                    )
                    .font(.headline)
                }
                .frame(maxWidth: .infinity)
                .frame(height: 56)
            }
            .buttonStyle(.borderedProminent)
            .buttonBorderShape(
                .roundedRectangle(radius: 16)
            )
            .disabled(!canSubmit)
        }
    }

    // MARK: - Success

    private var successContent: some View {
        VStack(spacing: 24) {

            Image(systemName: "envelope.badge.shield.half.filled")
                .font(.system(size: 48))
                .foregroundStyle(.green)

            VStack(spacing: 8) {

                Text("Solicitação recebida!")
                    .font(.title2.bold())

                Text(
                    "Se existir uma conta associada a esse e-mail, você receberá as instruções para redefinir sua senha."
                )
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            }

            Button("Voltar ao login") {
                dismiss()
            }
            .buttonStyle(.borderedProminent)
            .frame(maxWidth: .infinity)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Actions

    @MainActor
    private func sendRecoveryEmail() async {

        guard canSubmit else { return }

        isLoading = true
        errorMessage = nil

        defer {
            isLoading = false
        }

        do {
            try await Auth.auth().sendPasswordReset(
                withEmail: email.trimmingCharacters(
                    in: .whitespacesAndNewlines
                )
            )

            emailSent = true

        } catch {
            errorMessage = "Não foi possível processar a solicitação. Tente novamente."
        }
    }
}