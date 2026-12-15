import SwiftUI
import GoogleSignInSwift

struct LoginView: View {

    @State private var viewModel: LoginViewModel
    @State private var showRegister = false
    @State private var showForgotPassword = false

    private let authentication: any AuthenticationServicing

    init(authentication: any AuthenticationServicing) {
        self.authentication = authentication

        _viewModel = State(
            initialValue: LoginViewModel(
                authentication: authentication
            )
        )
    }

    var body: some View {

        ScrollView {

            VStack(alignment: .leading, spacing: 32) {

                // Header

                header

                //  Login Form

                loginForm

                //  Google Sign-In

                googleSignInSection

                //  Register

                registerSection

            }
            .frame(maxWidth: 480)
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 24)
            .padding(.vertical, 32)
        }
        .scrollDismissesKeyboard(.interactively)
        .appScreenBackground()
        .navigationDestination(
            isPresented: $showRegister
        ) {
            if let service = authentication as? AuthenticationService {
                RegisterView(authentication: service)
            }
        }
        .navigationDestination(
            isPresented: $showForgotPassword
        ) {
            ForgotPasswordView()
        }
    }

    //  Header

    private var header: some View {

        VStack(alignment: .leading, spacing: 24) {

            Image(systemName: "creditcard.fill")
                .font(.system(
                    size: 28,
                    weight: .semibold
                ))
                .foregroundStyle(.white)
                .frame(width: 64, height: 64)
                .background(
                    LinearGradient(
                        colors: [
                            Color.accentColor,
                            Color.accentColor.opacity(0.65)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    in: RoundedRectangle(
                        cornerRadius: 16,
                        style: .continuous
                    )
                )

            VStack(alignment: .leading, spacing: 8) {

                Text("Bem-vindo de volta!")
                    .font(.system(
                        size: 32,
                        weight: .bold,
                        design: .rounded
                    ))
                    .foregroundStyle(.primary)

                Text(
                    "Entre para continuar gerenciando suas assinaturas."
                )
                .font(.body)
                .foregroundStyle(.secondary)
                .fixedSize(
                    horizontal: false,
                    vertical: true
                )
            }
        }
        .frame(
            maxWidth: .infinity,
            alignment: .leading
        )
    }

    //  Login Form

    private var loginForm: some View {

        VStack(spacing: 24) {

            VStack(spacing: 16) {
                AuthTextField(
                    title: "E-mail",
                    placeholder: "seu@email.com",
                    icon: "envelope",
                    text: $viewModel.email,
                    keyboardType: .emailAddress,
                    contentType: .emailAddress
                )

                AuthTextField(
                    title: "Senha",
                    placeholder: "Digite sua senha",
                    icon: "lock",
                    text: $viewModel.password,
                    isSecure: true,
                    contentType: .password
                )
                
                HStack {
                    Spacer()

                    Button("Esqueceu sua senha?") {
                        showForgotPassword = true
                    }
                    .font(.subheadline.weight(.medium))
                }
            }

            //  Error

            if let errorMessage = viewModel.errorMessage {

                HStack(alignment: .top, spacing: 8) {

                    Image(
                        systemName: "exclamationmark.circle.fill"
                    )

                    Text(errorMessage)
                        .fixedSize(
                            horizontal: false,
                            vertical: true
                        )
                }
                .font(.footnote)
                .foregroundStyle(.red)
                .frame(
                    maxWidth: .infinity,
                    alignment: .leading
                )
            }

            //  Login Button

            Button {
                Task {
                    await viewModel.signIn()
                }
            } label: {

                HStack(spacing: 8) {

                    if viewModel.isSigningIn {
                        ProgressView()
                            .tint(.white)
                    }

                    Text(
                        viewModel.isSigningIn
                            ? "Entrando..."
                            : "Entrar"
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
            .disabled(
                !viewModel.canSignIn ||
                viewModel.isSigningInWithGoogle
            )
        }
    }

    //  Google Sign-In

    private var googleSignInSection: some View {

        VStack(spacing: 24) {

            HStack(spacing: 16) {

                Rectangle()
                    .fill(
                        Color.secondary.opacity(0.25)
                    )
                    .frame(height: 1)

                Text("ou continue com")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .fixedSize()

                Rectangle()
                    .fill(
                        Color.secondary.opacity(0.25)
                    )
                    .frame(height: 1)
            }

            GoogleSignInButton(
                viewModel: GoogleSignInButtonViewModel(
                    scheme: .light,
                    style: .wide,
                    state: viewModel.isSigningInWithGoogle
                        ? .disabled
                        : .normal
                )
            ) {
                Task {
                    await viewModel.signInWithGoogle()
                }
            }
            .frame(height: 56)
            .disabled(
                viewModel.isSigningIn ||
                viewModel.isSigningInWithGoogle
            )
        }
    }

    //  Register

    private var registerSection: some View {

        HStack(spacing: 8) {

            Text("Ainda não tem uma conta?")
                .foregroundStyle(.secondary)

            Button {
                showRegister = true
            } label: {
                Text("Crie sua conta")
                    .fontWeight(.semibold)
            }
            .disabled(
                viewModel.isSigningIn ||
                viewModel.isSigningInWithGoogle
            )
        }
        .font(.subheadline)
        .frame(maxWidth: .infinity)
    }
}

#Preview("Login") {
    LoginView(authentication: AuthenticationService.preview(authenticated: false))
        .environment(AppTheme.preview)
}
