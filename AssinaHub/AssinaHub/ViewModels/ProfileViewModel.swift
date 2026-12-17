import Foundation
import Observation

@MainActor
@Observable
final class ProfileViewModel {
    private let authentication: any AuthenticationServicing

    init(authentication: any AuthenticationServicing) {
        self.authentication = authentication
    }

    var hasUser: Bool {
        authentication.currentUser != nil
    }

    var displayName: String {
        authentication.currentUser?.name ?? "Nome não informado"
    }

    var displayEmail: String {
        authentication.currentUser?.email ?? "E-mail não informado"
    }

    var avatarURL: URL? {
        authentication.currentUser?.profilePhoto
    }

    func signOut() {
        authentication.logout()
    }
}
