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

## Telas
 
 <img width="220" alt="BemVindo" src="https://github.com/user-attachments/assets/51c8a557-f4b4-42c5-a9d1-905ef3e8892d" />
 <img width="220" alt="home1" src="https://github.com/user-attachments/assets/a0769dbb-31cf-4f75-a507-0dba766b3de7" />
 <img width="220" alt="home2" src="https://github.com/user-attachments/assets/ec4fcfcb-6d8b-4346-9377-9892be8c106e" />
 <img width="220" alt="lembretes" src="https://github.com/user-attachments/assets/81cfda76-e74a-4a3d-a1d5-18ce07a98dd1" />
 <img width="220" alt="perfil" src="https://github.com/user-attachments/assets/d41feeb1-b629-4bc7-95bb-482e4040b141" />
 <img width="220" alt="assinaturas01" src="https://github.com/user-attachments/assets/17c59d2d-bcb6-4402-955d-382f321b9014" />
 <img width="220" alt="assinaturas02" src="https://github.com/user-attachments/assets/6601c166-0ddf-4935-bb2d-16ab28b454cb" />
 <img width="220" alt="novaAssinatura01" src="https://github.com/user-attachments/assets/10a40625-8e7f-468e-be80-bd187179c24c" />
 <img width="220" alt="novaAssinatura02" src="https://github.com/user-attachments/assets/9edba682-31eb-41e2-9ee1-c224794c1219" />
 <img width="220" alt="novaAssinatura03" src="https://github.com/user-attachments/assets/1b26eb20-8cb3-4cd3-8978-caacbfafc1cc" />
 <img width="220" alt="dashboard" src="https://github.com/user-attachments/assets/d5f70d83-b163-4891-a842-4980d9dfc880" />
 <img width="220" alt="configuracao" src="https://github.com/user-attachments/assets/6783ecb4-6557-49e0-83b3-928b91bae7a5" />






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
