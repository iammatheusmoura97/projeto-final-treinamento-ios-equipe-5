# AssinaHub

Aplicativo acadêmico iOS da Equipe 5 para centralizar assinaturas recorrentes, acompanhar gastos e consultar próximas renovações.

## Proposta
O AssinaHub ajuda a visualizar serviços recorrentes em um só lugar: gastos mensais, categorias, próximas cobranças e histórico. A versão atual é um MVP com dados simulados e uma camada de integração REST opcional.

## Funcionalidades
- **Login:** e-mail e senha de demonstração; autenticação remota prevista na implementação REST.
- **Home:** resumo financeiro, atividades recentes, categorias e próximas renovações.
- **Assinaturas:** lista, busca, filtros, detalhes e ações de pausar/ativar/excluir em memória. Essas alterações ainda não são persistidas nem sincronizadas com o Dashboard.
- **Dashboard:** histórico e distribuição de gastos com gráficos.
- **Lembretes:** vencimentos próximos em modal, sem notificações push.
- **Configurações:** tema Sistema, Claro ou Escuro, com preferência persistida.
- **Perfil:** dados da sessão e logout.
- **Novo cadastro:** telas em desenvolvimento, sem salvamento completo.

## Arquitetura
Estrutura inspirada em MVVM com SwiftUI, `@Observable`, serviços e protocolos.

```text
AssinaHub/AssinaHub/
├── App/                 # AssinaHubApp, AppConfiguration
├── Navigation/          # AppRouter, abas e rotas
├── Models/              # Modelos de domínio
├── ViewModels/          # Estado e regras das telas
├── Views/               # Interfaces e componentes
├── Services/            # Autenticação, assinaturas, APIClient, BrandService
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
- **Sessão:** mantida em memória pelo serviço de autenticação; não é uma sessão persistente segura entre reinicializações.
- **Assinaturas:** a listagem permite mudanças em memória, mas não as salva em armazenamento local nem no backend.
- **Home e Dashboard:** consultam serviço mock ou serviço remoto, conforme configuração; não há cache persistente implementado.

## Tecnologias e dependências
Swift, SwiftUI, Observation, Swift Charts, Foundation, URLSession, UserDefaults e SF Symbols. Não foram identificados pacotes externos obrigatórios no projeto iOS. O projeto declara deployment target **iOS 27.0** e Swift language version **5.0**: use Xcode/SDK compatível ou ajuste o target após verificar as APIs.

## Tutorial: executar localmente no Mac (sem backend)

### Pré-requisitos
1. Um Mac com Xcode instalado e SDK compatível com o deployment target do projeto.
2. Um simulador iOS instalado no Xcode.
3. O repositório/ZIP do AssinaHub extraído.

### Passo a passo
1. Abra a pasta do projeto e dê dois cliques em `AssinaHub/AssinaHub.xcodeproj`.
2. No Xcode, abra `AssinaHub/AssinaHub/App/AppConfiguration.swift`.
3. Para rodar sem servidor, defina:
   ```swift
   static let useMockLogin = true
   static let useMockAPI = true
   ```
   **Atenção:** no ZIP original analisado, `useMockAPI` estava como `false`. Troque para `true` para não depender da API.
4. Selecione o scheme **AssinaHub** na barra superior do Xcode.
5. Selecione um simulador iPhone compatível com o target do projeto.
6. Execute **Product > Build** (`Cmd+B`) para verificar erros de compilação.
7. Se houver o erro `Cannot find type 'SubscriptionCategory' in scope`, abra `Views/Analytics/Components/CategorySpendingRowView.swift` e altere `case category(SubscriptionCategory)` para `case category(Category)`.
8. Execute **Product > Run** (`Cmd+R`) e aguarde o simulador abrir.
9. Faça login com:
   - **E-mail:** `demo@assinahub.com`
   - **Senha:** `demo123`
10. Teste Home, Assinaturas, Dashboard, Configurações e Perfil. Altere o tema, feche e reabra o app para verificar a persistência.

### Solução de problemas
- **Não compila:** confira a versão do Xcode, o deployment target e o tipo `Category` acima.
- **Erro de conexão:** confira se `useMockAPI = true` para uso sem backend.
- **Alterações de assinaturas desaparecem:** comportamento esperado; as mudanças são apenas em memória.
- **Login externo não funciona:** SSO não está integrado nesta versão.

## Execução com API REST (opcional)
1. Providencie e inicie separadamente um backend compatível; ele **não está incluído** no ZIP.
2. Em `AppConfiguration.swift`, defina `useMockAPI = false`.
3. Confira `apiBaseURL`, atualmente `http://127.0.0.1:3001`. No simulador, esse endereço pode acessar o Mac; em dispositivo físico, configure o IP do servidor na rede.
4. Verifique as políticas do **App Transport Security** para HTTP local. Prefira HTTPS em ambientes de distribuição.
5. Valide os endpoints de autenticação e Dashboard (`/api/auth/login`, `/api/auth/me`, `/api/dashboard/home`, `/api/dashboard/reminders` e `/api/dashboard/spending-history`).
6. O serviço de marcas do cadastro usa separadamente `http://localhost:3003/brands`; também requer um serviço externo.

## Equipe
- **Caique Jeronimo de Araújo Aléo:**
- **Felipe Suzuki da Cruz**
- **Matheus Moura Sousa**
- **Deyvid Santos da Silva**
- **Fabricio Fragoso Santos**

## Próximos passos
Concluir cadastro e persistência de assinaturas, sincronizar as ações da listagem com os dados do Dashboard, consolidar o backend, evoluir autenticação e notificações, e adicionar testes automatizados.

## Licença
Projeto acadêmico. Licença de distribuição não identificada no material analisado.
