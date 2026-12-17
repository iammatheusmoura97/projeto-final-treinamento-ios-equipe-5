import SwiftUI

struct AuthTextField: View {

    let title: String
    let placeholder: String
    let icon: String

    @Binding var text: String

    var isSecure = false
    var keyboardType: UIKeyboardType = .default
    var contentType: UITextContentType? = nil

    @State private var isPasswordVisible = false

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {

            Text(title)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.primary)

            HStack(spacing: 16) {

                Image(systemName: icon)
                    .font(.system(size: 18))
                    .foregroundStyle(.secondary)
                    .frame(width: 24)

                Group {
                    if isSecure && !isPasswordVisible {
                        SecureField(
                            placeholder,
                            text: $text
                        )
                    } else {
                        TextField(
                            placeholder,
                            text: $text
                        )
                        .keyboardType(keyboardType)
                        .textInputAutocapitalization(
                            keyboardType == .emailAddress
                                ? .never
                                : .sentences
                        )
                    }
                }
                .textContentType(contentType)
                .autocorrectionDisabled()

                if isSecure {
                    Button {
                        isPasswordVisible.toggle()
                    } label: {
                        Image(
                            systemName: isPasswordVisible
                                ? "eye.slash"
                                : "eye"
                        )
                        .foregroundStyle(.secondary)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(
                        isPasswordVisible
                            ? "Ocultar senha"
                            : "Mostrar senha"
                    )
                }
            }
            .padding(16)
            .frame(minHeight: 56)
            .background(
                Color(.secondarySystemGroupedBackground),
                in: RoundedRectangle(
                    cornerRadius: 16,
                    style: .continuous
                )
            )
            .overlay {
                RoundedRectangle(
                    cornerRadius: 16,
                    style: .continuous
                )
                .strokeBorder(
                    Color.primary.opacity(0.06),
                    lineWidth: 1
                )
            }
        }
    }
}
