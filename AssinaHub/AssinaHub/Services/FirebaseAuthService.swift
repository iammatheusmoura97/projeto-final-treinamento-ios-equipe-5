import Foundation
import FirebaseAuth
import FirebaseStorage

import FirebaseCore
import GoogleSignIn
import UIKit

@MainActor
final class FirebaseAuthService {
    func signIn(email: String, password: String) async throws -> AppUser {
        let normalizedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)

        do {
            let result = try await Auth.auth().signIn(
                withEmail: normalizedEmail,
                password: password
            )

            return map(result.user)
        } catch {

            throw error
        }
    }
    
    func signInWithGoogle() async throws -> AppUser {
        guard let clientID = FirebaseApp.app()?.options.clientID else {
            throw GoogleAuthError.missingClientID
        }

        guard let windowScene = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .first(where: { $0.activationState == .foregroundActive }),
              let rootViewController = windowScene.windows
                .first(where: { $0.isKeyWindow })?.rootViewController
        else {
            throw GoogleAuthError.missingViewController
        }

        GIDSignIn.sharedInstance.configuration = GIDConfiguration(
            clientID: clientID
        )

        let result = try await GIDSignIn.sharedInstance.signIn(
            withPresenting: rootViewController
        )

        guard let idToken = result.user.idToken?.tokenString else {
            throw GoogleAuthError.missingIDToken
        }

        let accessToken = result.user.accessToken.tokenString

        let credential = GoogleAuthProvider.credential(
            withIDToken: idToken,
            accessToken: accessToken
        )

        let authResult = try await Auth.auth().signIn(
            with: credential
        )

        return map(authResult.user)
    }

    func register(name: String, email: String, password: String, photoData: Data?) async throws -> AppUser {
        let result = try await Auth.auth().createUser(withEmail: email, password: password)
        let user = result.user
        let profile = user.createProfileChangeRequest()
        profile.displayName = name
        try await profile.commitChanges()
        if let photoData {
            // Only image data, not a local device path, is stored remotely.
            let reference = Storage.storage().reference().child("profile-photos/\(user.uid)/avatar.jpg")
            let metadata = StorageMetadata()
            metadata.contentType = "image/jpeg"
            _ = try await reference.putDataAsync(photoData, metadata: metadata)
            let url = try await reference.downloadURL()
            let photoUpdate = user.createProfileChangeRequest()
            photoUpdate.photoURL = url
            try await photoUpdate.commitChanges()
        }
        return map(user)
    }

    func refresh() async throws -> AppUser {
        guard let user = Auth.auth().currentUser else { throw FirebaseAuthError.noSession }
        try await user.reload()
        return map(user)
    }

//    func token() async throws -> String {
//        guard let user = Auth.auth().currentUser else { throw FirebaseAuthError.noSession }
//        return try await user.getIDToken()
//    }
    func token() async throws -> String {
        guard let user = Auth.auth().currentUser else {
            throw FirebaseAuthError.noSession
        }

        let result = try await user.getIDTokenResult(forcingRefresh: true)

        #if DEBUG
        print("[Firebase] ID token renovado | expira em: \(result.expirationDate)")
        #endif

        return result.token
    }

    func logout() throws {
        try Auth.auth().signOut()
    }
    
    func signOutGoogle() {
        GIDSignIn.sharedInstance.signOut()
    }
    
    func resetPassword(email: String) async throws {
        try await Auth.auth().sendPasswordReset(
            withEmail: email
        )
    }

    func currentUser() -> AppUser? { Auth.auth().currentUser.map(map) }

    private func map(_ user: User) -> AppUser {
        AppUser(id: user.uid, name: user.displayName, email: user.email, profilePhoto: user.photoURL)
    }
}
// TRATAMENTO DE ERROS FIREBASE E GOOGLEAUTH

private enum FirebaseAuthError: LocalizedError {
    case noSession
    var errorDescription: String? { "Nenhuma sessão Firebase ativa." }
}

private enum GoogleAuthError: LocalizedError {

    case missingClientID
    case missingViewController
    case missingIDToken

    var errorDescription: String? {
        switch self {

        case .missingClientID:
            return "Não foi possível identificar a configuração do Google."

        case .missingViewController:
            return "Não foi possível abrir a autenticação do Google."

        case .missingIDToken:
            return "O Google não retornou uma credencial válida."
        }
    }
}
