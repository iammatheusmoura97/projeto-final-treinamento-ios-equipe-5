import Foundation
import Observation

@MainActor
@Observable
final class LoginViewModel {
    private static let demoEmail = "demo@assinahub.com"
    private static let demoPassword = "demo123"

    private let authentication: any AuthenticationServicing

    var email = ""
    var password = ""
    var isMockEnabled = false {
        didSet {
            guard isMockEnabled != oldValue else { return }
            applyMockMode(isMockEnabled)
        }
    }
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

    private func applyMockMode(_ enabled: Bool) {
        email = enabled ? Self.demoEmail : ""
        password = enabled ? Self.demoPassword : ""
        errorMessage = nil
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
