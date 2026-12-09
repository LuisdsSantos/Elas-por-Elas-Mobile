# Elas por Elas — Mobile (Flutter & Dart)

Aplicativo mobile multiplataforma (**Android** e **iOS**) do projeto **Elas por Elas**, voltado à prevenção e ao enfrentamento da violência contra a mulher em Pernambuco. Conecta mulheres à rede pública de apoio, profissionais voluntárias verificadas e rodas de conversa anônimas moderadas.

## Ecossistema do Projeto

| Repositório | Stack | Papel |
|---|---|---|
| `Elas-por-Elas-Back` | Java 21, Spring Boot 3.5, PostgreSQL, Flyway, JWT | API REST compartilhada (`/api/v1/*`) |
| `Elas-por-Elas-Front` | HTML5, CSS3, JS Vanilla, Leaflet, OSRM | Aplicação Web |
| **`Elas-por-Elas-Mobile`** (este repositório) | **Flutter 3.50+ & Dart** | **Aplicativo Mobile (Android / iOS)** |

## Funcionalidades Implementadas

- **Segurança e Privacidade:** botão **Saída Rápida** em todas as telas sensíveis (limpa sessão e estado sensível em memória e substitui a pilha por uma Calculadora funcional), `FLAG_SECURE` no Android + `PrivacyShieldWrapper` para ocultar prévia em apps recentes, diálogo de transparência de GPS e atalhos **190 / 180 / 188** 100% offline.
- **Jornada sem Login:** Onboarding, Hub Inicial, Quem Somos + FAQ, **Triagem Guiada** (árvore de 9 perguntas Sim/Não com filtro por município/bairro) e **Diretório de Voluntárias Verificadas**.
- **Mapa Interativo e Rotas OSRM:** mapa nativo (`flutter_map`) com os postos da API (e fallback dos 8 pontos de referência de PE), filtros por categoria/município, GPS opcional, modo **Marcar origem no mapa**, rota pelas ruas (Carro / A pé) via OSRM com fallback e **Rota até o mais próximo**.
- **Contas, Meu Apoio e Recuperação de Senha:** login unificado com redirecionamento por perfil (`USER`, `VOLUNTARIA`, `ADMIN`), renovação proativa de JWT (`/auth/refresh`), alteração de senha autenticada, recuperação e redefinição de senha via token de uso único (`/redefinir-senha`) e favoritos sincronizados em tempo real.
- **Painel da Voluntária:** status de verificação (`EM_ANALISE`/`APROVADA`), checklist de completude, switch de disponibilidade, edição completa com prévia ao vivo, 5 guias offline, desativação de conta e **Moderação ao vivo + Escala de turnos**.
- **Painel Administrativo (`ROLE_ADMIN`):** KPIs, busca/filtro, CRUD completo de pontos de apoio com **Map Picker interativo** e aba **Voluntárias** para aprovar cadastros pendentes.
- **Roda de Conversa Anônima (`EP-10`):** entrada apenas com apelido + combinados, filtro anti-PII, detecção de risco (`190` / `188` CVV), feedback transparente de confirmação/falha de entrega e sincronização automática por polling (4s) entre clientes. *(Modo demonstração isolado exclusivamente em `--dart-define=MOCK_MODE=true`.)*

## Arquitetura (MVVM + Repository)

```text
lib/
├── core/config/        # AppConfig (--dart-define=APP_ENV, API_URL, MOCK_MODE)
├── data/
│   ├── models/         # DTOs da API, OSRM e Roda de Conversa
│   ├── repositories/   # Auth, Session, SupportNetwork, MySupport, VolunteerProfile, AdminUnits, Community
│   └── services/       # ApiClient (JWT + refresh), SecureSessionStorage, LocalCache, Location, OSRM, Launcher
├── domain/             # Modelos imutáveis, catálogo PE, motor de triagem, Haversine e CommunitySafetyGuard
└── ui/
    ├── core/           # Tema WCAG AA, GoRouter com guards por role, Saída Rápida, PrivacyShield, widgets base
    └── features/       # onboarding, home, about, triage, map, volunteers, auth, my_support, volunteer_panel, admin_panel, community
```

## Como Executar Localmente

1. Suba o back-end (`Elas-por-Elas-Back`) em `http://localhost:8080`.
2. Instale dependências e rode o app:

```bash
flutter pub get

# Emulador Android (padrão já aponta para http://10.0.2.2:8080/api/v1)
flutter run

# Apontando para staging/produção HTTPS
flutter run --dart-define=APP_ENV=staging --dart-define=API_URL=https://sua-api/api/v1

# Modo de demonstração (dados locais simulados nas rodas)
flutter run --dart-define=MOCK_MODE=true
```

## Análise Estática e Testes Automatizados

```bash
flutter analyze
flutter test
```

## Assinatura Android e Builds de Release

Builds de release (`flutter build apk --release` ou `flutter build appbundle --release`) **exigem assinatura de produção configurada fora do Git** e falham com erro explícito se as credenciais estiverem ausentes:

1. Copie `android/key.properties.example` para `android/key.properties` (ignorado pelo `.gitignore`) e aponte `storeFile` para seu arquivo `.jks` fora do repositório — **ou** exporte `ANDROID_KEYSTORE_PATH`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS` e `ANDROID_KEY_PASSWORD`.
2. Gere o artefato com o script parametrizado:

```bash
./tool/build_release.sh prod appbundle https://api.elasporelas.org.br/api/v1
```

Consulte detalhes completos em [docs/DEPLOY_RELEASE.md](docs/DEPLOY_RELEASE.md), [docs/LEVANTAMENTO.md](docs/LEVANTAMENTO.md) e [docs/BACKLOG.md](docs/BACKLOG.md).
