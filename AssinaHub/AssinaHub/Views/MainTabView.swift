import SwiftUI

struct MainTabView: View {
    var body: some View {
        TabView {
            Tab("Home", systemImage: "house") {
                NavigationStack {
                    HomeView()
                }
            }
            Tab("Assinaturas", systemImage: "creditcard") {
                NavigationStack {
                    // Trocar ContentUnavailable quando tiver a view feita
                    ContentUnavailableView("Em desenvolvimento", systemImage: "creditcard")
                        .navigationTitle("Assinaturas")
                }
            }
            Tab("Dashboard", systemImage: "chart.bar.xaxis") {
                NavigationStack {
                    // Trocar ContentUnavailable quando tiver a view feita

                    ContentUnavailableView("Em desenvolvimento", systemImage: "chart.bar.xaxis")
                        .navigationTitle("Dashboard")
                }
            }
            Tab("Configurações", systemImage: "gearshape") {
                NavigationStack { SettingsView() }
            }
        }
    }
}
