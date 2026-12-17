import Foundation

struct AppUser: Identifiable, Hashable, Sendable {
    let id: String
    let name: String?
    let email: String?
    var profilePhoto: URL?

    init(
        id: String,
        name: String?,
        email: String?,
        profilePhoto: URL? = nil
    ) {
        self.id = id
        self.name = name
        self.email = email
        self.profilePhoto = profilePhoto
    }
}
