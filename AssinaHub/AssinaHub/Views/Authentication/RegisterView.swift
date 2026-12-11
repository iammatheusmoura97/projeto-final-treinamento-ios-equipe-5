import SwiftUI
import PhotosUI
import UIKit

struct RegisterView: View {

    @State private var viewModel: RegisterViewModel
    @State private var selectedPhoto: PhotosPickerItem?

    @Environment(\.dismiss) private var dismiss

    init(authentication: AuthenticationService) {
        _viewModel = State(
            initialValue: RegisterViewModel(
                authentication: authentication
            )
        )
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 32) {

                // Header

                header

                // Avatar

                avatarSection

                // Form

                registrationForm

                // Footer

                footer

            }
            .frame(maxWidth: 480)
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 24)
            .padding(.vertical, 32)
        }
        .scrollDismissesKeyboard(.interactively)
        .appScreenBackground()
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .onChange(of: selectedPhoto) { _, photo in
            Task {
                await loadPhoto(photo)
            }
        }
    }

    // Header

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {

            Text("Crie sua conta")
                .font(.system(
                    size: 32,
                    weight: .bold,
                    design: .rounded
                ))

            Text(
                "Comece a organizar suas assinaturas em um só lugar."
            )
            .font(.body)
            .foregroundStyle(.secondary)
            .fixedSize(
                horizontal: false,
                vertical: true
            )
        }
        .frame(
            maxWidth: .infinity,
            alignment: .leading
        )
    }

    // Avatar

    private var avatarSection: some View {
        VStack(spacing: 16) {

            ZStack(alignment: .bottomTrailing) {

                PhotosPicker(
                    selection: $selectedPhoto,
                    matching: .images
                ) {
                    Group {
                        if let data = viewModel.photoData,
                           let image = UIImage(data: data) {

                            Image(uiImage: image)
                                .resizable()
                                .scaledToFill()

                        } else {
                            Image(
                                systemName: "person.crop.circle.fill"
                            )
                            .resizable()
                            .scaledToFit()
                            .foregroundStyle(.secondary)
                        }
                    }
                    .frame(width: 96, height: 96)
                    .clipShape(Circle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(
                    viewModel.photoData == nil
                        ? "Adicionar foto"
                        : "Alterar foto"
                )

                // Botão de remoção sobreposto ao avatar
                if viewModel.photoData != nil {
                    Button {
                        selectedPhoto = nil
                        viewModel.photoData = nil
                    } label: {
                        Image(systemName: "trash.fill")
                            .font(.system(
                                size: 12,
                                weight: .semibold
                            ))
                            .foregroundStyle(.white)
                            .frame(width: 32, height: 32)
                            .background(
                                .red,
                                in: Circle()
                            )
                            .overlay {
                                Circle()
                                    .strokeBorder(
                                        Color(.systemBackground),
                                        lineWidth: 2
                                    )
                            }
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Remover foto")
                    .offset(x: 8, y: 8)
                }
            }
            .frame(width: 96, height: 96)

            Text(
                viewModel.photoData == nil
                    ? "Adicionar foto (opcional)"
                    : "Toque na foto para alterar"
            )
            .font(.footnote)
            .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }

    // Registration Form

    private var registrationForm: some View {
        VStack(spacing: 24) {

            VStack(spacing: 16) {

                AuthTextField(
                    title: "Nome",
                    placeholder: "Seu nome completo",
                    icon: "person",
                    text: $viewModel.name,
                    contentType: .name
                )

                AuthTextField(
                    title: "E-mail",
                    placeholder: "seu@email.com",
                    icon: "envelope",
                    text: $viewModel.email,
                    keyboardType: .emailAddress,
                    contentType: .emailAddress
                )

                AuthTextField(
                    title: "Senha",
                    placeholder: "Mínimo de 6 caracteres",
                    icon: "lock",
                    text: $viewModel.password,
                    isSecure: true,
                    contentType: .newPassword
                )
            }

            // Validation

            if let errorMessage = viewModel.errorMessage {
                HStack(alignment: .top, spacing: 8) {

                    Image(
                        systemName: "exclamationmark.circle.fill"
                    )

                    Text(errorMessage)
                        .fixedSize(
                            horizontal: false,
                            vertical: true
                        )
                }
                .font(.footnote)
                .foregroundStyle(.red)
                .frame(
                    maxWidth: .infinity,
                    alignment: .leading
                )
            }

            // Register Button

            Button {
                Task {
                    await viewModel.register()
                }
            } label: {
                HStack(spacing: 8) {

                    if viewModel.isRegistering {
                        ProgressView()
                            .tint(.white)
                    }

                    Text(
                        viewModel.isRegistering
                            ? "Criando sua conta..."
                            : "Criar conta"
                    )
                    .font(.headline)
                }
                .frame(maxWidth: .infinity)
                .frame(height: 56)
            }
            .buttonStyle(.borderedProminent)
            .buttonBorderShape(
                .roundedRectangle(radius: 16)
            )
            .disabled(!viewModel.canRegister)
        }
    }

    // Footer

    private var footer: some View {
        HStack(spacing: 8) {

            Text("Já tem uma conta?")
                .foregroundStyle(.secondary)

            Button("Entrar") {
                dismiss()
            }
            .fontWeight(.semibold)
        }
        .font(.subheadline)
        .frame(maxWidth: .infinity)
    }

    // Photo Loading

    @MainActor
    private func loadPhoto(
        _ photo: PhotosPickerItem?
    ) async {

        guard let photo else {
            return
        }

        guard let data = try? await photo.loadTransferable(
            type: Data.self
        ),
        let image = UIImage(data: data),
        let jpeg = image.jpegData(
            compressionQuality: 0.75
        ) else {
            return
        }

        // Evita restaurar uma foto removida enquanto o carregamento estava em andamento.
        guard selectedPhoto == photo else {
            return
        }

        viewModel.photoData = jpeg
    }
}

#Preview {
    RegisterView(authentication: AuthenticationService.preview(authenticated: false))
        .environment(AppTheme.preview)
}
