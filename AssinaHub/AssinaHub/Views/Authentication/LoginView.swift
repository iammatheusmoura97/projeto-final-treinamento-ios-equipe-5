import SwiftUI

struct LoginView: View {
    private enum Field: Hashable {
        case email
        case password
    }

    @State private var viewModel: LoginViewModel
    @FocusState private var focusedField: Field?

    init(authentication: any AuthenticationServicing) {
        _viewModel = State(initialValue: LoginViewModel(authentication: authentication))
    }

    var body: some View {
        Form {
            Section {
                LoginHeaderView()
                    .listRowInsets(EdgeInsets(top: 12, leading: 0, bottom: 12, trailing: 0))
                    .listRowBackground(Color.clear)
            }
        
            Toggle("Mock", isOn: $viewModel.isMockEnabled)
                .toggleStyle(.switch)
                .tint(.red)
            
            Section("Acesso") {
                TextField("E-mail", text: $viewModel.email)
                    .textContentType(.emailAddress)
                    #if os(iOS)
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    #endif
                    .autocorrectionDisabled()
                    .submitLabel(.next)
                    .focused($focusedField, equals: .email)
                    .onSubmit { focusedField = .password }
                    .accessibilityLabel("E-mail")

                SecureField("Senha", text: $viewModel.password)
                    .textContentType(.password)
                    .submitLabel(.go)
                    .focused($focusedField, equals: .password)
                    .onSubmit { submit() }
                    .accessibilityLabel("Senha")
            }

            Section {
                Button {
                    submit()
                } label: {
                    HStack(spacing: 8) {
                        if viewModel.isSigningIn {
                            ProgressView()
                        }
                        Text(viewModel.isSigningIn ? "Entrando…" : "Entrar")
                            .fontWeight(.semibold)
                    }
                    .frame(maxWidth: .infinity, minHeight: 36)
                }
                .buttonStyle(.borderedProminent)
                .disabled(!viewModel.canSignIn)
                .listRowInsets(EdgeInsets())
                .listRowBackground(Color.clear)
            } footer: {
                if let errorMessage = viewModel.errorMessage {
                    Label(errorMessage, systemImage: "exclamationmark.circle")
                        .font(.footnote)
                        .foregroundStyle(.red)
                }
            }
        }
        .formStyle(.grouped)
        .appScreenBackground()
        .scrollDismissesKeyboard(.interactively)
    }

    private func submit() {
        focusedField = nil
        Task { await viewModel.signIn() }
    }
}

private struct LoginHeaderView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Image(systemName: "creditcard.fill")
                .font(.title2)
                .foregroundStyle(Color.accentColor)
                .padding(16)
                .background(
                    Color.accentColor.opacity(0.14),
                    in: RoundedRectangle(cornerRadius: 16, style: .continuous)
                )
                .accessibilityHidden(true)

            Text("AssinaHub")
                .font(.largeTitle.bold())

            Text("Organize suas assinaturas e saiba o que vence a seguir.")
                .foregroundStyle(.secondary)
        }
    }
}

#Preview("Login") {
    LoginView(authentication: AuthenticationService.preview(authenticated: false))
        .environment(AppTheme.preview)
}
