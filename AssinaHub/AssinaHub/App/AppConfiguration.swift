import Foundation

nonisolated enum AppConfiguration {
    // true: formulário por e-mail e senha habilitado
    // false: botão da Apple apenas visual. (TODO: Implementar SSO Google com Firebase também)
    static let useFirebaseAuth = true
    static let useMockLogin = false

    // true: usa dados mockados em memória; false: consome a API REST
    static let useMockAPI = false

    // IPv4 explícito: o Colima faz port-forward só em 127.0.0.1 (localhost resolve primeiro para ::1)
    static let apiBaseURL = URL(string: "https://assina-hub-back.onrender.com")!
}
	
