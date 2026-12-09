import SwiftUI

struct ProfileView: View {
    @State private var viewModel: ProfileViewModel

    init(authentication: any AuthenticationServicing) {
        _viewModel = State(initialValue: ProfileViewModel(authentication: authentication))
    }

    var body: some View {
        Group {
            if viewModel.hasUser {
                List {
                    Section("Minha conta") {
                        HStack(spacing: 12) {
                            ProfileAvatarView(url: viewModel.avatarURL, size: 44)
                            VStack(alignment: .leading, spacing: 4) {
                                Text(viewModel.displayName)
                                    .font(.headline)
                                Text(viewModel.displayEmail)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .padding(.vertical, 4)
                    }

                    Section {
                        Button("Sair", role: .destructive) {
                            viewModel.signOut()
                        }
                    }
                }
            } else {
                ContentUnavailableView(
                    "Nenhuma conta ativa",
                    systemImage: "person.crop.circle.badge.exclamationmark",
                    description: Text("Faça login novamente para visualizar os dados do seu perfil.")
                )
            }
        }
        .appScreenBackground()
        .navigationTitle("Perfil")
    }
}

#Preview("Autenticado") {
    NavigationStack {
        ProfileView(authentication: AuthenticationService.preview(authenticated: true))
    }
    .environment(AppTheme.preview)
}

#Preview("Sem usuário") {
    NavigationStack {
        ProfileView(authentication: AuthenticationService.preview(authenticated: false))
    }
    .environment(AppTheme.preview)
}
