# AssinaHub

**Controle suas assinaturas, acompanhe seus gastos e antecipe renovações.**

Projeto acadêmico da **Equipe 5**, desenvolvido no treinamento iOS da Capgemini. O AssinaHub é um aplicativo iOS em SwiftUI que centraliza uma visão das assinaturas recorrentes e transforma cobranças dispersas em informações de fácil consulta.

> **Estado desta versão:** MVP demonstrativo, com autenticação e dados financeiros simulados. Não há integração com bancos, pagamentos, provedores de login ou backend de produção. A aba **Assinaturas** ainda exibe uma mensagem de desenvolvimento.

## Proposta e problema

Serviços de streaming, produtividade e armazenamento criam cobranças recorrentes em datas diferentes. A proposta do AssinaHub é reunir valores, categorias e próximas renovações em um só lugar, apoiando o planejamento financeiro e a identificação de despesas recorrentes.

## Funcionalidades disponíveis

| Área | Implementação nesta versão |
| --- | --- |
| Login | Formulário de e-mail e senha com credenciais demonstrativas, validação e mensagem de erro. Logout pelo perfil. |
| Home | Total mensal, quantidade de assinaturas ativas, indicador demonstrativo de economia, renovações próximas e atividades recentes. |
| Gráfico da Home | Distribuição de gastos por categoria, com seleção interativa e períodos de 1, 3 ou 12 meses. Os períodos são projeções do total mensal, não histórico real. |
| Lembretes | Lista em modal das assinaturas com vencimento em até 7 dias; não são notificações push. |
| Dashboard | Histórico de gastos simulado de seis meses, gráfico interativo, distribuição por categoria e dica baseada na próxima renovação. |
| Configurações | Aparência Sistema / Claro / Escuro, com preferência persistida em `UserDefaults`. |
| Perfil | Nome e e-mail da conta demo, avatar opcional e saída da sessão. |
| Assinaturas | Aba presente na navegação, mas listagem completa ainda não integrada na versão analisada. |

### Fluxo de navegação

```text
AssinaHubApp
├── Sem autenticação → LoginView
└── Autenticado → MainTabView
    ├── HomeView → Lembretes (sheet) / Perfil (NavigationStack)
    ├── Assinaturas → Tela provisória "Em desenvolvimento"
    ├── AnalyticsView (Dashboard)
    └── SettingsView
```

## Arquitetura

O código segue uma **separação de responsabilidades inspirada em MVVM**, com protocolos para abstrair serviços e estado observável usando `@Observable`.

```text
AssinaHub/AssinaHub/
├── App/             # AssinaHubApp e AppConfiguration
├── Navigation/      # AppRouter, AppTab, AppRoute e RouterPath
├── Models/          # AppUser, Subscription, AnalyticsModels e LoadState
├── ViewModels/      # Login, Home, Analytics, Settings e Profile
├── Views/           # Telas e componentes SwiftUI reutilizáveis
├── Services/        # AuthenticationService, SubscriptionService, Formatting
├── Design/          # AppTheme e aparência das assinaturas
└── Resources/       # Assets.xcassets e cores adaptativas
```

**Fluxo de dados:** `View → ViewModel → protocolo de Service → implementação mock → Models → ViewModel → View`.

- `AssinaHubApp.swift` cria os serviços e objetos compartilhados, escolhe Login ou MainTabView conforme a sessão e aplica o esquema de cores.
- `AppRouter.swift` mantém a aba selecionada, pilhas de navegação por aba e a apresentação de lembretes.
- `AuthenticationServicing` desacopla a interface de login da implementação concreta. A sessão fica apenas em memória.
- `SubscriptionServicing` define a consulta de dados da Home e do histórico. `MockSubscriptionService` devolve amostras, estado vazio ou falha, facilitando previews.
- `AppTheme` centraliza tokens visuais e salva a aparência em `UserDefaults` usando a chave `appAppearance`.
- `HomeViewModel` e `AnalyticsViewModel` calculam indicadores derivados e tratam estados `idle`, `loading`, `loaded` e `failed`.

**Persistência:** somente a preferência de aparência é persistida localmente nesta versão. Os dados de assinaturas são gerados pelo serviço mock e não são salvos pelo usuário.

## Tecnologias e dependências

- **Swift**, **SwiftUI** e **Observation** para interface e estado.
- **Swift Charts** (`Charts`) para gráficos.
- **Foundation / UserDefaults** para formatação e persistência de preferência.
- **SF Symbols** e catálogo de cores adaptativas para identidade visual.
- **Xcode** e simulador iOS para compilação e demonstração.
- **Sem bibliotecas de terceiros declaradas** no projeto analisado; Firebase e provedores SSO não estão integrados.

**Configuração identificada no `.xcodeproj`:** deployment target iOS **27.0**, Swift language version **5.0** e versão do app **1.0**. Utilize uma versão de Xcode com SDK e simulador compatíveis com esse target; caso não esteja disponível, ajuste o deployment target e revise a compatibilidade das APIs antes de compilar.

## Como executar

1. Em um Mac, instale o Xcode compatível com o deployment target configurado.
2. Clone o repositório:
   ```bash
   git clone git@github.com:iammatheusmoura97/projeto-final-treinamento-ios-equipe-5.git
   cd projeto-final-treinamento-ios-equipe-5
   ```
   Alternativamente, extraia o ZIP fornecido. Para reproduzir a versão documentada, use o conteúdo da branch `develop` incluída no arquivo analisado.
3. Abra `AssinaHub/AssinaHub.xcodeproj` no Xcode.
4. Selecione o scheme **AssinaHub** e um simulador compatível.
5. Execute com **⌘R**.
6. Entre com as credenciais **exclusivamente demonstrativas**:
   - E-mail: `demo@assinahub.com`
   - Senha: `demo123`
7. Explore Home, Dashboard, Configurações e Perfil. Em Configurações, alterne entre Sistema, Claro e Escuro; a preferência é mantida após reiniciar o aplicativo.

**Configuração de autenticação:** `App/AppConfiguration.swift` define `useMockLogin = true`. Alterar para `false` **não ativa SSO**: a implementação atual passa a retornar erro de login externo não configurado. Não há acesso automático à Home sem preencher as credenciais na versão enviada.

## Prints e demonstração

Os prints reais precisam ser capturados no simulador Xcode, pois o repositório analisado não contém capturas de tela nem GIFs do app. Sugestão de organização:

```text
docs/
  screenshots/
    login.png
    home-light.png
    home-dark.png
    dashboard.png
    settings.png
    profile.png
  demo/
    walkthrough.gif
```

Após capturá-los, insira no README:

```markdown
![Login](docs/screenshots/login.png)
![Home em tema claro](docs/screenshots/home-light.png)
![Dashboard](docs/screenshots/dashboard.png)
![Configurações](docs/screenshots/settings.png)
```

## Integrantes

- **Caique Jeronimo de Araújo Aléo**: estrutura inicial da `MainTabView`, tela de login, Configurações, definição e persistência do tema, tela de Perfil.
- **Felipe Suzuki da Cruz**
- **Matheus Moura de Sousa**
- **Deyvid Santos da Silva**
- **Fabricio Fragoso Santos**

A atribuição detalhada dos demais módulos aos outros integrantes deve ser confirmada com a equipe antes da entrega; os nomes acima não implicam autoria individual de telas específicas.

## Limitações e próximos passos

- Implementar listagem e cadastro/edição/exclusão de assinaturas na navegação principal.
- Substituir `MockSubscriptionService` por armazenamento local ou backend, com dados do próprio usuário.
- Adicionar autenticação real (por exemplo, provedores SSO), tratamento seguro de sessão e recuperação de conta.
- Evoluir lembretes locais e permissões de notificações, se fizer sentido para o produto.
- Introduzir testes automatizados para regras de cálculo, navegação e serviços.
- Revisar os indicadores de economia e projeção para usar dados reais e metodologia documentada.

## Licença

Projeto acadêmico. Nenhum arquivo de licença foi identificado na versão analisada; confirme com a equipe antes de declarar uma licença de distribuição.
