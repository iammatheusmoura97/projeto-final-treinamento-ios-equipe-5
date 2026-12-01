import SwiftUI

struct SettingsView: View {
    @AppStorage(AppTheme.appearanceKey) private var appearance: AppAppearance = .system

    var body: some View {
        Form {
            Section("Preferências") {
                Picker("Aparência", selection: $appearance) {
                    ForEach(AppAppearance.allCases, id: \.self) { option in
                        Text(option.title).tag(option)
                    }
                }
            }
        }
        .navigationTitle("Configurações")
    }
}
