import Foundation
import Observation

@MainActor
@Observable
final class LoginViewModel {
    private let authentication: any AuthenticationServicing

    var email = ""
    var password = ""
    private(set) var isSigningIn = false
    private(set) var errorMessage: String?

    init(authentication: any AuthenticationServicing) {
        self.authentication = authentication
    }

    var canSignIn: Bool {
        !email.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !password.isEmpty
            && !isSigningIn
    }

    func signIn() async {
        guard canSignIn else { return }
        isSigningIn = true
        errorMessage = nil
        defer { isSigningIn = false }

        do {
            try await authentication.signIn(email: email, password: password)
            guard !Task.isCancelled else { return }
            password = ""
        } catch is CancellationError {
            return
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
