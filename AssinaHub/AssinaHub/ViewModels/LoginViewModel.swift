import Foundation
import Observation

@MainActor
@Observable
final class LoginViewModel {
    private static let demoEmail = "demo@assinahub.com"
    private static let demoPassword = "demo123"

    private let authentication: any AuthenticationServicing
    
    private(set) var isSigningInWithGoogle = false // carregamento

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
    
    func signInWithGoogle() async {

        guard !isSigningIn && !isSigningInWithGoogle else {
            return
        }

        isSigningInWithGoogle = true
        errorMessage = nil

        defer {
            isSigningInWithGoogle = false
        }

        do {
            try await authentication.signInWithGoogle()

            password = ""

        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
