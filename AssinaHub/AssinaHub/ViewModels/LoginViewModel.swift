import Foundation
import Observation

@MainActor
@Observable
final class LoginViewModel {
    var email = ""
    var password = ""

    private(set) var isSigningIn = false
    private(set) var errorMessage: String?

    var canSignIn: Bool {
        !email.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !password.isEmpty
            && !isSigningIn
    }

    func signIn(using authentication: AuthenticationService) async {
        guard canSignIn else { return }

        isSigningIn = true
        errorMessage = nil
        defer { isSigningIn = false }

        do {
            try await authentication.signIn(email: email, password: password)
            password = ""
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
