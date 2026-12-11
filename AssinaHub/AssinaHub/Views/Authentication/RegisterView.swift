import SwiftUI
import PhotosUI

struct RegisterView: View {

    let onRegister: (
        String,
        String,
        String,
        Data?
    ) async throws -> Void

    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var email = ""
    @State private var password = ""

    @State private var selectedPhoto: PhotosPickerItem?
    @State private var photoData: Data?

    @State private var isRegistering = false
    @State private var errorMessage: String?

    private var canRegister: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        && email.contains("@")
        && password.count >= 6
        && !isRegistering
    }

    var body: some View {
        Form {

            Section {
                VStack(spacing: 16) {

                    avatar

                    Text("Criar conta")
                        .font(.largeTitle.bold())

                    Text("Comece a organizar suas assinaturas.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 20)
                .listRowBackground(Color.clear)
            }

            Section("Dados pessoais") {

                TextField("Nome completo", text: $name)
                    .textContentType(.name)

                TextField("E-mail", text: $email)
                    .textContentType(.emailAddress)
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()

                SecureField("Senha", text: $password)
                    .textContentType(.newPassword)

            }

            Section {
                Button {
                    register()
                } label: {

                    HStack(spacing: 8) {

                        if isRegistering {
                            ProgressView()
                        }

                        Text(
                            isRegistering
                            ? "Criando conta..."
                            : "Criar minha conta"
                        )
                        .fontWeight(.semibold)
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .disabled(!canRegister)

            } footer: {

                if let errorMessage {
                    Text(errorMessage)
                        .foregroundStyle(.red)
                } else {
                    Text("A senha deve conter pelo menos 6 caracteres.")
                }
            }

            Section {
                Button("Já tenho uma conta") {
                    dismiss()
                }
                .frame(maxWidth: .infinity)
            }
        }
        .navigationTitle("Cadastro")
        .navigationBarTitleDisplayMode(.inline)
        .scrollDismissesKeyboard(.interactively)
        .onChange(of: selectedPhoto) { _, newPhoto in
            Task {
                photoData = try? await newPhoto?.loadTransferable(
                    type: Data.self
                )
            }
        }
    }

    private var avatar: some View {
        PhotosPicker(
            selection: $selectedPhoto,
            matching: .images
        ) {

            VStack(spacing: 8) {

                Group {
                    if let photoData,
                       let image = UIImage(data: photoData) {

                        Image(uiImage: image)
                            .resizable()
                            .scaledToFill()

                    } else {

                        Image(systemName: "person.crop.circle.fill")
                            .resizable()
                            .scaledToFit()
                            .foregroundStyle(.secondary)
                    }
                }
                .frame(width: 100, height: 100)
                .clipShape(Circle())

                Label(
                    "Adicionar foto",
                    systemImage: "camera"
                )
                .font(.subheadline)
            }
        }
    }

    private func register() {
        guard canRegister else { return }

        isRegistering = true
        errorMessage = nil

        Task {
            defer { isRegistering = false }

            do {
                try await onRegister(
                    name.trimmingCharacters(in: .whitespacesAndNewlines),
                    email.trimmingCharacters(in: .whitespacesAndNewlines),
                    password,
                    photoData
                )

                dismiss()

            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }
}