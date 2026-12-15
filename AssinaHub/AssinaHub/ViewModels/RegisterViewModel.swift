import Foundation
import Observation

@MainActor
@Observable
final class RegisterViewModel {
    private let authentication: AuthenticationService
    var name = ""
    var email = ""
    var password = ""
    var photoData: Data?
    private(set) var isRegistering = false
    private(set) var errorMessage: String?

    init(authentication: AuthenticationService) { self.authentication = authentication }

    var canRegister: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        email.contains("@") && password.count >= 6 && !isRegistering
    }

    func register() async {
        guard canRegister else { return }
        isRegistering = true
        errorMessage = nil
        defer { isRegistering = false }
        do {
            try await authentication.register(
                name: name.trimmingCharacters(in: .whitespacesAndNewlines),
                email: email.trimmingCharacters(in: .whitespacesAndNewlines),
                password: password,
                photoData: photoData
            )
            password = ""
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
