import SwiftUI

struct SettingsView: View {
    @State private var viewModel: SettingsViewModel

    init(theme: AppTheme) {
        _viewModel = State(initialValue: SettingsViewModel(theme: theme))
    }

    var body: some View {
        Form {
            Section("Preferências") {
                Picker("Aparência", selection: $viewModel.selectedAppearance) {
                    ForEach(viewModel.availableAppearances) { option in
                        Text(option.title).tag(option)
                    }
                }
            }
        }
        .formStyle(.grouped)
        .navigationTitle("Configurações")
    }
}

#Preview("Configurações") {
    let theme = AppTheme.preview
    NavigationStack {
        SettingsView(theme: theme)
    }
    .environment(theme)
}
