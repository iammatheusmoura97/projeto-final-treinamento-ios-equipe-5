import SwiftUI

struct ProfileView: View {
    @Environment(AuthenticationService.self) private var authentication

    var body: some View {
        List {
            if let user = authentication.currentUser {
                Section("Minha conta") {
                    HStack(spacing: 12) {
                        ProfileAvatarView(url: user.profilePhoto)
                        VStack(alignment: .leading, spacing: 4) {
                            Text(user.name ?? "Nome não informado").font(.headline)
                            Text(user.email ?? "E-mail não informado").foregroundStyle(.secondary)
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
            Section {
                Button("Sair", role: .destructive) { authentication.logout() }
            }
        }
        .navigationTitle("Perfil")
    }
}
