import Foundation
import Observation

@MainActor
protocol AuthenticationServicing: AnyObject {
    var currentUser: AppUser? { get }
    var accessToken: String? { get }
    var isAuthenticated: Bool { get }

    @discardableResult
    func signIn(
        email: String,
        password: String
    ) async throws -> AppUser

    @discardableResult
    func register(
        name: String,
        email: String,
        password: String,
        photoData: Data?
    ) async throws -> AppUser

    @discardableResult
    func refreshCurrentUser() async throws -> AppUser
    
    @discardableResult
    func signInWithGoogle() async throws -> AppUser

    func logout()
}

@MainActor
@Observable
final class AuthenticationService: AuthenticationServicing {
    private let firebase = FirebaseAuthService()
    private let apiClient: APIClient
    private let useMockAPI: Bool

    private(set) var currentUser: AppUser?
    private(set) var accessToken: String?

    var isAuthenticated: Bool { currentUser != nil }

    init(
        apiClient: APIClient = APIClient(),
        useMockAPI: Bool = AppConfiguration.useMockAPI,
        initialUser: AppUser? = nil,
        initialToken: String? = nil
    ) {
        self.apiClient = apiClient
        self.useMockAPI = useMockAPI
        self.currentUser = initialUser ?? (AppConfiguration.useFirebaseAuth ? firebase.currentUser() : nil)
        self.accessToken = initialToken
    }
    
    func firebaseIDToken() async throws -> String {
        try await firebase.token()
    }
    
    @discardableResult
    func register(
        name: String,
        email: String,
        password: String,
        photoData: Data?
    ) async throws -> AppUser {

        let user = try await firebase.register(
            name: name,
            email: email,
            password: password,
            photoData: photoData
        )

        currentUser = user
        accessToken = try? await firebase.token()

        return user
    }

    @discardableResult
    func signIn(email: String, password: String) async throws -> AppUser {
        if AppConfiguration.useFirebaseAuth {
            let user = try await firebase.signIn(email: email, password: password)
            currentUser = user
            accessToken = try? await firebase.token()
            return user
        }
        guard AppConfiguration.useMockLogin else {
            throw SignInError.ssoNotImplemented
        }

        let normalizedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()

        if useMockAPI {
            guard normalizedEmail == "demo@assinahub.com", password == "demo123" else {
                throw SignInError.invalidCredentials
            }
            let user = AppUser(id: "demo-user", name: "Conta demo", email: normalizedEmail)
            currentUser = user
            accessToken = "mock-token"
            return user
        }

        let response: LoginResponseDTO = try await apiClient.post(
            path: "/api/auth/login",
            body: LoginRequestDTO(email: normalizedEmail, password: password)
        )

        let user = response.user.toModel()
        accessToken = response.token
        currentUser = user
        return user
    }
    
    @discardableResult
    func signInWithGoogle() async throws -> AppUser {

        let user = try await firebase.signInWithGoogle()

        currentUser = user
        accessToken = try? await firebase.token()

        return user
    }

    @discardableResult
    func refreshCurrentUser() async throws -> AppUser {
        if AppConfiguration.useFirebaseAuth {
            let user = try await firebase.refresh()
            currentUser = user
            accessToken = try? await firebase.token()
            return user
        }
        if useMockAPI {
            guard let currentUser else { throw APIError.missingAccessToken }
            return currentUser
        }

        guard let accessToken else {
            throw APIError.missingAccessToken
        }

        let dto: LoginResponseDTO.UserDTO = try await apiClient.get(
            path: "/api/auth/me",
            bearerToken: accessToken
        )
        let user = dto.toModel()
        currentUser = user
        return user
    }

    func logout() {
        if AppConfiguration.useFirebaseAuth {
            try? firebase.logout()
            firebase.signOutGoogle()
        }
        currentUser = nil
        accessToken = nil
    }

    static func preview(authenticated: Bool = true) -> AuthenticationService {
        let user = authenticated
            ? AppUser(id: "preview-user", name: "Conta demo", email: "demo@assinahub.com")
            : nil
        return AuthenticationService(
            useMockAPI: true,
            initialUser: user,
            initialToken: authenticated ? "preview-token" : nil
        )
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

private nonisolated struct LoginRequestDTO: Encodable, Sendable {
    let email: String
    let password: String
}

private nonisolated struct LoginResponseDTO: Decodable, Sendable {
    struct UserDTO: Decodable, Sendable {
        let id: String
        let name: String?
        let email: String?
        let profilePhoto: URL?

        @MainActor
        func toModel() -> AppUser {
            AppUser(id: id, name: name, email: email, profilePhoto: profilePhoto)
        }
    }

    let token: String
    let user: UserDTO
}
