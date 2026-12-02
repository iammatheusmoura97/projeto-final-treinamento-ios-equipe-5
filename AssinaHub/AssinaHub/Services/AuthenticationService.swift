import Foundation
import Observation

@MainActor
protocol AuthenticationServicing: AnyObject {
    var currentUser: AppUser? { get }
    var isAuthenticated: Bool { get }

    @discardableResult
    func signIn(email: String, password: String) async throws -> AppUser
    func logout()
}

@MainActor
@Observable
final class AuthenticationService: AuthenticationServicing {
    private(set) var currentUser: AppUser?

    var isAuthenticated: Bool { currentUser != nil }

    init(initialUser: AppUser? = nil) {
        self.currentUser = initialUser
    }

    // Validação temporária para teste local. Não autentica uma conta real.
    @discardableResult
    func signIn(email: String, password: String) async throws -> AppUser {
        guard AppConfiguration.useMockLogin else {
            throw SignInError.ssoNotImplemented
        }

        let normalizedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard normalizedEmail == "demo@assinahub.com", password == "demo123" else {
            throw SignInError.invalidCredentials
        }

        let user = AppUser(id: "demo-user", name: "Conta demo", email: normalizedEmail)
        currentUser = user
        return user
    }

    func logout() {
        currentUser = nil
    }

    static func preview(authenticated: Bool = true) -> AuthenticationService {
        let user = authenticated
            ? AppUser(id: "preview-user", name: "Conta demo", email: "demo@assinahub.com")
            : nil
        return AuthenticationService(initialUser: user)
    }

    private enum SignInError: LocalizedError {
        case invalidCredentials
        case ssoNotImplemented

        var errorDescription: String? {
            switch self {
            case .invalidCredentials:
                "E-mail ou senha incorretos para a conta demo."
            case .ssoNotImplemented:
                "Login externo ainda não está configurado neste ambiente."
            }
        }
    }
}
