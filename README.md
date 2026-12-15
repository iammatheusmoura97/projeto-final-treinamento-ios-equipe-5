# AssinaHub

Aplicativo acadêmico iOS da Equipe 5 para centralizar assinaturas recorrentes, acompanhar gastos e consultar próximas renovações.

## Proposta
O AssinaHub ajuda a visualizar serviços recorrentes em um só lugar: gastos mensais, categorias, próximas cobranças e histórico. A versão atual integra autenticação via Firebase (e-mail/senha e Google), consome uma API REST hospedada e mantém dados simulados como alternativa para execução offline.

## Funcionalidades
- **Autenticação:** login e cadastro por e-mail e senha com Firebase Auth, login com Google (SSO), recuperação de senha e logout. O login mock (`demo@assinahub.com` / `demo123`) continua disponível via configuração.
- **Home:** resumo financeiro, atividades recentes, categorias e próximas renovações.
- **Assinaturas:** lista, busca, filtros, detalhes, edição, pausar/ativar e excluir, sincronizados com a API (`/api/subscriptions`) quando `useMockAPI = false`; em modo mock as alterações ficam apenas em memória.
- **Nova assinatura:** fluxo de cadastro (seleção de marca, valor e periodicidade, informações adicionais) integrado aos endpoints de marcas e de assinaturas.
- **Dashboard:** histórico e distribuição de gastos com gráficos.
- **Lembretes:** vencimentos próximos em modal, sem notificações push.
- **Configurações:** tema Sistema, Claro ou Escuro, com preferência persistida.
- **Perfil:** dados da sessão e logout.

## Arquitetura
Estrutura inspirada em MVVM com SwiftUI, `@Observable`, serviços e protocolos.

```text
AssinaHub/AssinaHub/
├── App/                 # AssinaHubApp, AppConfiguration
├── Navigation/          # AppRouter, abas e rotas
├── Models/              # Modelos de domínio
├── ViewModels/          # Estado e regras das telas
├── Views/               # Interfaces e componentes
├── Services/            # Autenticação (Firebase), assinaturas, nova assinatura, APIClient, BrandService
├── Design/              # AppTheme e identidade visual
└── Resources/           # Assets
```

Fluxo principal: `View → ViewModel → Service → Model`. `AssinaHubApp` configura os serviços e a sessão; `AppRouter` organiza a navegação.

## Onde está a persistência?

### Preferência de tema (persistência local funcional)
- **Arquivo:** `AssinaHub/AssinaHub/Design/AppTheme.swift`
- **Mecanismo:** `UserDefaults.standard`
- **Chave:** `appAppearance`
- **Funcionamento:** o `AppTheme` lê a preferência no `init` e salva a nova escolha quando `appearance` muda.
- **Interface:** `AssinaHub/AssinaHub/Views/Settings/SettingsView.swift`, com lógica de estado em `ViewModels/SettingsViewModel.swift`.
- **Aplicação global:** `AssinaHub/AssinaHub/App/AssinaHubApp.swift`.

A preferência fica armazenada no contêiner local do aplicativo no simulador ou dispositivo; **não há arquivo JSON ou banco SQLite de assinaturas** no projeto fornecido.

### Demais dados
- **Sessão:** gerenciada pelo Firebase Auth (o SDK mantém a sessão do usuário); o token é usado nas chamadas à API.
- **Assinaturas, Home e Dashboard:** vêm da API REST (ou do serviço mock, conforme configuração). Não há cache local nem banco local (SwiftData/Core Data/SQLite).

## Tecnologias e dependências
Swift, SwiftUI, Observation, Swift Charts, Foundation, URLSession, UserDefaults e SF Symbols.

Pacotes via Swift Package Manager:
- **firebase-ios-sdk** (Firebase Auth)
- **GoogleSignIn-iOS** (login com Google)

O projeto declara deployment target **iOS 27.0** e Swift language version **5.0**: use Xcode/SDK compatível ou ajuste o target após verificar as APIs. O arquivo `GoogleService-Info.plist` já está em `AssinaHub/AssinaHub/`.

## Configuração (`AppConfiguration.swift`)
| Flag | Valor atual | Efeito |
|---|---|---|
| `useFirebaseAuth` | `true` | Usa Firebase Auth para login/cadastro |
| `useMockLogin` | `false` | `true` usa login simulado |
| `useMockAPI` | `false` | `true` usa dados simulados em memória |
| `apiBaseURL` | `https://assina-hub-back.onrender.com` | URL da API REST |

## Tutorial: executar localmente no Mac

### Pré-requisitos
1. Mac com Xcode e SDK compatível com o deployment target.
2. Um simulador iOS instalado.
3. Repositório clonado.

### Passo a passo
1. Abra `AssinaHub/AssinaHub.xcodeproj` e aguarde a resolução dos pacotes Swift.
2. Para rodar sem backend, em `AssinaHub/AssinaHub/App/AppConfiguration.swift` defina `useMockLogin = true` e `useMockAPI = true` (e `useFirebaseAuth = false`, se necessário).
3. Selecione o scheme **AssinaHub** e um simulador iPhone.
4. Compile (`Cmd+B`) e execute (`Cmd+R`).
5. No modo mock, entre com `demo@assinahub.com` / `demo123`. Com a configuração padrão, use uma conta Firebase (crie pela tela de cadastro) ou o login com Google.
6. Teste Home, Assinaturas, Nova assinatura, Dashboard, Configurações e Perfil. Altere o tema, feche e reabra o app para verificar a persistência.

### Solução de problemas
- **Não compila:** confira a versão do Xcode, o deployment target e a resolução dos pacotes.
- **Erro de conexão:** a API está hospedada no Render e pode demorar a responder na primeira chamada; ou use `useMockAPI = true`.
- **Alterações somem no modo mock:** esperado; ficam apenas em memória.

## API REST
O backend é externo (não incluído neste repositório). Endpoints utilizados:
- Auth: `/api/auth/login`, `/api/auth/me`
- Dashboard: `/api/dashboard/home`, `/api/dashboard/reminders`, `/api/dashboard/spending-history`
- Assinaturas: `/api/subscriptions` (listar, criar, atualizar, status, excluir)
- Marcas: `/api/brands`

## Equipe
- **Caique Jeronimo de Araújo Aléo:**
- **Felipe Suzuki da Cruz**
- **Matheus Moura Sousa**
- **Deyvid Santos da Silva**
- **Fabricio Fragoso Santos**

## Próximos passos
Adicionar notificações de lembretes, cache local, testes automatizados e evoluir o tratamento de erros e a experiência offline.

## Licença
Projeto acadêmico. Licença de distribuição não identificada no material analisado.
