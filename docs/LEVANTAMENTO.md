# Levantamento Completo — Elas por Elas Mobile (Flutter & Dart)

> **Data do levantamento:** 08/12/2026  
> **Base analisada:** Back-End (`elas-por-elas`) e Front-End Web (`Elas-por-Elas-2026`), considerando integralmente todas as alterações realizadas em **08/12/2026**.  
> **Objetivo:** Mapear domínio, requisitos funcionais e não funcionais, contratos de API, identidade visual, arquitetura mobile, requisitos de segurança/privacidade e lacunas técnicas para construção do aplicativo **Elas por Elas** em **Flutter e Dart** (Android e iOS).

---

## 1. Visão Geral do Produto e Princípios Inegociáveis

O **Elas por Elas** é uma plataforma social e educativa voltada à prevenção e ao enfrentamento da violência contra a mulher em **Pernambuco** (com foco inicial em Recife, Olinda, Jaboatão dos Guararapes, Paulista, Caruaru e Petrolina, expansível para todo o estado).

### Princípios do produto (devem ser preservados no Mobile)
1. **Acesso sem cadastro para quem busca ajuda:** a mulher pode responder à triagem, consultar o mapa, traçar rotas e contatar serviços públicos ou voluntárias **sem criar conta** e sem fornecer nome, CPF ou e-mail.
2. **Privacidade e segurança física em primeiro lugar:** a plataforma **não coleta relatos**, não armazena dados sobre agressores, não salva a localização GPS da usuária no servidor e oferece mecanismo permanente de **Saída Rápida**.
3. **Gratuidade total:** tanto o uso do app quanto o atendimento das profissionais voluntárias são 100% gratuitos.
4. **Informação verificada:** unidades públicas e registros profissionais de voluntárias (CRP, OAB, CRESS, COREN etc.) passam por verificação da equipe administrativa antes de ficarem visíveis ao público.
5. **Limites claros e transparência:** o aplicativo **não substitui canais oficiais de emergência** (`190` Polícia Militar, `180` Central de Atendimento à Mulher, `188` CVV, `192` SAMU) e não registra boletins de ocorrência.

---

## 2. Estado Atual do Ecossistema e Alterações de Hoje (08/12/2026)

### 2.1 Back-End (`elas-por-elas`)
- **Stack:** Java 21, Spring Boot 3.5.16, Maven, PostgreSQL, Flyway (migrations `V1` a `V4`), Spring Security + JWT (`jjwt 0.12.6`, expiração padrão de 60 minutos), SpringDoc OpenAPI (`/swagger-ui.html`), Docker Compose.
- **Alterações realizadas hoje (08/12/2026):**
  - `58ea0b3` — **`V4__seed_unidades_apoio.sql`**: criação de migration idempotente que popula **8 unidades públicas reais de apoio em Pernambuco**, já marcadas como `ativa = TRUE`, `status = 'APROVADA'` e `verificado_em = CURRENT_TIMESTAMP`, com coordenadas geográficas, horários, categorias, modalidades e vínculos em `unidade_servico`:
    1. **DEAM Santo Amaro** (Recife — Santo Amaro, 24h, `DELEGACIA`, `-8.0482, -34.8786`)
    2. **Centro de Referência Clarice Lispector** (Recife — Boa Vista, `CENTRO_REFERENCIA`, `-8.0597, -34.8893`)
    3. **Defensoria Pública — NUDEM** (Recife — Boa Vista, `DEFENSORIA`, `-8.0628, -34.8838`)
    4. **Hospital da Mulher do Recife Dra. Mercês Pontes Cunha** (Recife — Curado, 24h, `SAUDE`, `-8.0751, -34.9616`)
    5. **CRAS Boa Viagem** (Recife — Boa Viagem, `ASSISTENCIA`, `-8.1219, -34.9006`)
    6. **CEAM Márcia Dangremon** (Olinda — Bairro Novo, `CENTRO_REFERENCIA`, `-7.9971, -34.8414`)
    7. **DEAM Jaboatão** (Jaboatão dos Guararapes — Prazeres, `DELEGACIA`, `-8.1617, -34.9182`)
    8. **CRM Maria Bonita** (Caruaru — Maurício de Nassau, `CENTRO_REFERENCIA`, `-8.2736, -35.9739`)
  - `f7fb242` — **`.gitignore`**: proteção de `.env` e artefatos de build (`target/`).

### 2.2 Front-End Web (`Elas-por-Elas-2026`)
- **Stack:** HTML5, CSS3, JavaScript Vanilla, Leaflet 1.9.4 (tiles ArcGIS World Street Map), roteamento OSRM, Google Fonts (`Ubuntu`, `Poppins`, `Quicksand`).
- **Alterações realizadas hoje (08/12/2026):**
  - `40b5d26` — **Cliente de API para unidades e roteamento `ADMIN`** (`js/api.js`, `js/auth.js`):
    - Novos clientes `listarTiposServico`, `listarUnidades`, `criarUnidade`, `atualizarUnidade`, `excluirUnidade`.
    - Redirecionamento automático pós-login e na navegação para contas com role `ADMIN` direto para o painel administrativo (`admin.html`), enquanto `USER` vai para `meu-apoio.html` e `VOLUNTARIA` vai para `painel.html`.
  - `9c23502` — **Painel Administrativo de Pontos de Apoio** (`html/admin.html`, `js/admin.js`, `css/style.css`):
    - Acesso protegido para `ROLE_ADMIN`.
    - Dashboard com 3 indicadores: **Total cadastrados**, **Visíveis no mapa** (com lat/lng) e **Municípios atendidos**.
    - Busca em tempo real por nome/bairro/município/endereço e filtro por categoria.
    - **CRUD completo** de pontos de apoio (`POST/PUT/DELETE /api/v1/unidades`), incluindo checkboxes dinâmicos de tipos de serviço (`GET /api/v1/tipos-servico`), chips de modalidades (`PRESENCIAL`, `ONLINE`, `TELEFONE`, `WHATSAPP`), sugestões de municípios/bairros de PE e máscara de telefone.
    - **Map Picker interativo**: mapa clicável com marcador arrastável sincronizado bidirecionalmente com os campos de Latitude/Longitude, validação `[-90, 90]` / `[-180, 180]` e botão **"Limpar pin"**.
    - Modal de confirmação de exclusão.
  - `408e541` — **Traçado de Rotas no Mapa via OSRM e Origem Customizada** (`html/mapa.html`, `js/mapa.js`, `css/style.css`):
    - **Traçado de rota real pelas ruas** via OSRM público com estratégia de fallback:
      - Modo **Carro (`driving`)**: tenta `router.project-osrm.org` → fallback `routing.openstreetmap.de/routed-car`.
      - Modo **A pé (`foot`)**: tenta `routing.openstreetmap.de/routed-foot` → fallback `router.project-osrm.org` estimando velocidade de caminhada (`distancia / 1.25 m/s`).
      - Fallback final: linha reta tracejada + distância Haversine + aviso para abrir no Google Maps.
    - **Card flutuante de rota**: badge ("Ponto mais próximo" ou "Rota no mapa"), nome do destino, distância e tempo estimado, seletor **Carro / A pé**, botão limpar rota e link externo para **Google Maps** com `origin`, `destination` e `travelmode`.
    - **Botão "Rota até o mais próximo"**: encontra automaticamente o ponto mais próximo dentre os filtros ativos e traça a rota.
    - **Modo "Marcar origem no mapa"**: permite tocar em qualquer ponto do mapa para definir um ponto de partida sem depender de GPS (útil por privacidade ou falha de GPS), gerando um pin azul arrastável que recalcula a distância e a rota automaticamente ao ser movido.

---

## 3. Perfis de Usuário e Regras de Acesso

| Perfil / Role | Cadastro | Acesso / Telas | Redirecionamento pós-login |
|---|---|---|---|
| **Anônima (Visitante)** | Não necessário | Boas-vindas, Início, Triagem (Buscar), Mapa + Rotas OSRM, Rede de Voluntárias, Quem Somos, FAQ, Emergência (190/180/188), Roda de Conversa (futuro) | — |
| **Usuária Comum (`USER`)** | `POST /api/v1/auth/cadastro` | Tudo da visitante + **Meu Apoio** (salvar/remover unidades e profissionais favoritos) + atualizar município (`PATCH /auth/me`) | `Meu Apoio` (ou tela de origem se veio via `voltar`) |
| **Voluntária (`VOLUNTARIA`)** | `POST /api/v1/auth/cadastro-voluntaria` (cria conta + perfil `EM_ANALISE`) | Tudo da visitante + **Painel da Voluntária**: status de aprovação, checklist de completude (5 itens), toggle disponibilidade/pausa, edição de perfil com prévia, materiais/guias, desativação de perfil (+ moderação/rodas quando back-end existir) | `Painel da Voluntária` (ou tela de origem se veio via `voltar`) |
| **Administradora (`ADMIN`)** | Promovida via banco/gestão interna | Tudo da visitante + **Painel Administrativo**: métricas, busca/filtro, CRUD de Unidades de Apoio com Map Picker (+ futura fila de verificação de voluntárias) | `Painel Administrativo` (ou tela de origem se veio via `voltar`) |

---

## 4. Mapeamento Completo de Funcionalidades (Web → Mobile)

| Página Web | Status da API | Funcionalidade Principal | Adaptação Recomendada no Mobile (Flutter) |
|---|---|---|---|
| `index.html` | Estática | Apresentação, escolha "Buscar ajuda" vs "Sou voluntária", FAQ, emergência | **Onboarding / Boas-vindas** (exibido no primeiro acesso ou acessível pelo menu) + acesso rápido direto ao Hub |
| `inicio.html` | Estática | Hub central com 4 caminhos (Formulário, Postos próximos, Voluntárias, Roda), carrossel passo a passo, expectativas e emergência | **Tab Início** da `NavigationBar` inferior com cards grandes acessíveis, atalho 190/180 e botão Saída Rápida |
| `buscar.html` | **Real** (`/unidades` + `/profissionais`) | Árvore de decisão (9 perguntas Sim/Não, alerta urgente 190 na 1ª pergunta) → resultado orientado → filtro por município e priorização por bairro → cards com detalhes, ligar, WhatsApp e salvar | **Fluxo de Triagem** com animação suave entre perguntas, barra de progresso, bottom sheet de município/bairro e lista de resultados unificada |
| `mapa.html` | **Real** (`/unidades` + OSRM) | Mapa interativo com 5 categorias, busca, município, GPS, **Marcar origem no mapa**, **Rota até o mais próximo**, **Rotas OSRM (carro/a pé)**, card de rota, abrir Google Maps, ligar e salvar | **Tab Mapa** em tela cheia com `flutter_map`, barra de busca/filtros no topo, `DraggableScrollableSheet` com lista ordenada por distância, card flutuante de rota OSRM e ações nativas |
| `voluntarias.html` | **Real** (`/profissionais`) | Diretório de profissionais verificadas, contadores, filtros por área/município/modalidade/texto, modal de perfil completo, dicas de primeiro contato, WhatsApp/Ligar, salvar e denúncia de perfil | **Tab Voluntárias** com chips horizontais de área, filtros em bottom sheet e tela/modal de detalhes com ações em 1 toque |
| `meu-apoio.html` | **Real** (`/meu-apoio`) | Lista de unidades e voluntárias salvas pela conta autenticada, aviso se item ficou indisponível, ligar e remover | **Tab Meu Apoio** (se deslogada, mostra convite acolhedor para entrar/criar conta explicando que é opcional) |
| `login.html` | **Real** (`/auth/login`) | Login por e-mail/senha, mostrar/ocultar senha, retorno à página de origem (`voltar`), links de cadastro | Tela **Entrar** com validação em tempo real, redirecionamento baseado na role (`USER`, `VOLUNTARIA`, `ADMIN`) |
| `cadastro-usuaria.html` | **Real** (`/auth/cadastro`) | Cadastro simples (`nome`, `email`, `senha`, `cidadeUf` opcional) | Tela **Criar Conta (Usuária)** com confirmação de senha e seletor opcional de município |
| `cadastro.html` | **Real** (`/auth/cadastro-voluntaria`) | Cadastro de voluntária (`nome`, `email`, `telefone`, `area`, `registroProfissional`, `senha`) criando perfil `EM_ANALISE` | Tela **Seja Voluntária** com máscara de telefone `(81) 90000-0000` e seletor de área |
| `painel.html` | **Parcial** (`/profissionais/me` real; rodas/moderação/turnos/senha simulados) | Status verificação, checklist 0–100%, toggle disponibilidade, edição de perfil com prévia ao vivo, 5 guias educativos, desativar perfil | **Área da Voluntária** com abas internas: Início, Meu Perfil (com prévia), Guias/Materiais (100% funcional offline), Conta (e Moderação/Rodas na Fase 2) |
| `admin.html` *(Novo hoje)* | **Real** (`/unidades` CRUD + `/tipos-servico`) | Métricas, listagem/busca/filtro de unidades, formulário de cadastro/edição com **Map Picker**, exclusão confirmada | **Área Administrativa** acessível apenas para `ADMIN`, com lista de pontos, filtro, formulário em seções + tela/widget de **Map Picker** interativo |
| `chat.html` | **Simulada** (sem API ainda) | Entrada com apelido + validação anti-PII + aceite de combinados, 4 rodas (Acolhimento, Recomeços, Mães, Autoestima), respostas rápidas, detecção de PII/190/188 | **Fase 2 (Back-End Real-Time)**: implementar após criação da API/WebSocket no back-end (ou disponibilizar inicialmente como tela informativa / modo beta) |
| `quem-somos.html` | Estática | Missão, o que fazemos, limites da plataforma, princípios, equipe | Tela **Sobre / Quem Somos** + **FAQ** acessível pelo menu/perfil |

---

## 5. Contratos da API REST (`elas-por-elas`)

Base local padrão: `http://localhost:8080/api/v1` (Emulador Android: `http://10.0.2.2:8080/api/v1`).  
Autenticação: Header `Authorization: Bearer <JWT>` (validade padrão: `60` minutos).

### 5.1 Endpoints Disponíveis Hoje

| Módulo | Método e Rota | Auth / Role | Observações |
|---|---|---|---|
| Saúde | `GET /health` | Público | Verifica disponibilidade básica da API |
| Auth | `POST /auth/cadastro` | Público | Cria conta `USER` → retorna `AuthResponse` (`token`, `tipo`, `expiraEmMinutos`, `usuaria`) |
| Auth | `POST /auth/cadastro-voluntaria` | Público | Cria conta `VOLUNTARIA` + perfil `EM_ANALISE` → retorna `{ auth, perfil }` |
| Auth | `POST /auth/login` | Público | Autentica e retorna `AuthResponse` |
| Auth | `GET /auth/me` | Autenticado | Dados da usuária logada (`id`, `nome`, `email`, `cidadeUf`, `role`, `criadoEm`) |
| Auth | `PATCH /auth/me` | Autenticado | Atualiza apenas `cidadeUf` |
| Unidades | `GET /unidades` | Público | Query opcionais: `cidade`, `bairro`. Retorna unidades ativas com `servicos[]`, `categoria`, `horarioFuncionamento`, `modalidades[]`, `latitude`, `longitude` |
| Unidades | `GET /unidades/{id}` | Público | Detalhe de uma unidade ativa |
| Unidades | `POST /unidades` | `ADMIN` | Cria unidade (já verifica automaticamente no service) |
| Unidades | `PUT /unidades/{id}` | `ADMIN` | Atualiza unidade existente |
| Unidades | `DELETE /unidades/{id}` | `ADMIN` | Exclui unidade permanentemente |
| Unidades | `POST /unidades/{id}/verificacao` | `ADMIN` | Marca unidade como verificada |
| Tipos de Serviço | `GET /tipos-servico` | Público | Lista os 9 códigos oficiais (`PSICOLOGICO`, `JURIDICO`, `ASSISTENCIA_SOCIAL`, `SAUDE_MULHER`, `VIOLENCIA_DOMESTICA`, `ORIENTACAO_PROFISSIONAL`, `APOIO_FINANCEIRO`, `DELEGACIA`, `OUTROS`) |
| Tipos de Serviço | `POST/PUT/DELETE /tipos-servico` | `ADMIN` | Gestão de categorias de serviço |
| Profissionais | `GET /profissionais` | Público | Query opcional: `cidadeUf`. Retorna **apenas** `ativa=true` e `verificadoEm != null` |
| Profissionais | `GET /profissionais/{id}` | Público | Detalhe de profissional ativa e verificada |
| Profissionais | `GET /profissionais/me` | Autenticado | Perfil da própria voluntária (mesmo `EM_ANALISE` ou em pausa) |
| Profissionais | `POST /profissionais/me` | Autenticado | Cria perfil profissional para usuária existente |
| Profissionais | `PUT /profissionais/me` | Autenticado | Atualiza perfil (`registroProfissional`, `biografia`, `cidadeUf`, `unidadeIds`, `telefone`, `area`, `profissao`, `bairro`, `endereco`, `modalidades`, `disponibilidade`, `servicoCodigos`) |
| Profissionais | `PATCH /profissionais/me/disponibilidade` | Autenticado | Body `{"disponivel": true\|false}` — pausa ou reativa visibilidade pública |
| Profissionais | `DELETE /profissionais/me` | Autenticado | Desativa perfil (soft delete) |
| Profissionais | `POST /profissionais/{id}/verificacao` | `ADMIN` | Aprova/verifica perfil profissional |
| Meu Apoio | `GET /meu-apoio` | Autenticado | Lista favoritos (`id`, `unidadeId`, `unidadeNome`, `profissionalId`, `profissionalNome`, `criadoEm`) |
| Meu Apoio | `POST /meu-apoio` | Autenticado | Body exclusivo: `{ unidadeId }` **ou** `{ profissionalId }` |
| Meu Apoio | `DELETE /meu-apoio/{id}` | Autenticado | Remove favorito pelo `id` do registro `meu_apoio` |
| Endereços | `GET/POST/PUT /enderecos` | `ADMIN` | Gestão normalizada de endereços |

### 5.2 Domínios e Enumerações Oficiais
- **Áreas de voluntária (`area`):** `PSICOLOGIA`, `DIREITO`, `SERVICO_SOCIAL`, `SAUDE`, `CARREIRA`, `OUTRA`.
- **Categorias de posto (`categoria`):** `DELEGACIA`, `CENTRO_REFERENCIA`, `DEFENSORIA`, `SAUDE`, `ASSISTENCIA`.
- **Modalidades (`modalidades`):** `PRESENCIAL`, `ONLINE`, `TELEFONE`, `WHATSAPP`.
- **Padrão de erros da API (`ApiExceptionHandler`):** JSON `{ timestamp, status, error, details? }` com códigos `400`, `401`, `403`, `404`.

---

## 6. Identidade Visual e Design System (Extraído da Web)

O aplicativo mobile deve manter fidelidade visual ao `Elas-por-Elas-2026`, adaptado às diretrizes nativas de Material 3 / Cupertino:

### 6.1 Paleta de Cores
| Token | Hex | Uso principal |
|---|---|---|
| `coral` | `#D8735C` | Marca/Logo, CTAs de ação principal, destaques acolhedores |
| `coralDark` | `#B9553F` | Ações destrutivas/urgentes, rotas a pé, categoria Delegacia/Carreira |
| `roxo` | `#A57BDB` | Botões primários secundários, bordas de contorno, destaques |
| `roxoClaro` | `#D4BDF0` | Superfícies suaves, badges |
| `lilasClaro` | `#F1E8FC` | Fundo de cards informativos e estados hover/selected |
| `roxoEscuro` | `#4A1D7E` | Ações de alto contraste, títulos fortes, traçado de rota de carro |
| `marrom` | `#8A2B1A` | Acentos de alerta/emergência |
| `texto` | `#3B3B3B` | Texto principal |
| `cinzaLinha` | `#CFCFCF` | Divisores e bordas sutis |
| `branco` | `#FFFFFF` | Fundo principal |

### 6.2 Cores Semânticas por Categoria / Área
- **Delegacia / Carreira:** `#B9553F`
- **Centro de Referência / Psicologia:** `#7B4FC4`
- **Defensoria / Direito:** `#2F6FB0`
- **Saúde:** `#C2185B`
- **Assistência Social / Serviço Social:** `#2E7D5B`

### 6.3 Tipografia e Assets
- **Fontes (`google_fonts`):** `Ubuntu` (marca e títulos principais), `Poppins` (botões, labels e subtítulos em destaque), `Quicksand` (corpo de texto legível e acolhedor).
- **Assets reutilizáveis de `Elas-por-Elas-2026/assets/`:** `hero-punhos.png`, `icone-ajuda.png`, `icone-voluntaria.png`, `mao-simbolo.png`, `mapa-mulher.png`, `sobre-mulher.png`, `favicon.svg`.

---

## 7. Requisitos Específicos de Mobile: Segurança, Privacidade e Offline

Em um aplicativo voltado a mulheres em situação de violência, decisões de mobile têm impacto direto na **segurança física da usuária**:

1. **Saída Rápida Mobile (Equivalente seguro ao `window.location.replace`):**
   - Botão discreto e sempre acessível (e/ou gesto rápido configurável, ex.: duplo toque no topo ou chacoalhar).
   - Ao acionar: limpa imediatamente o token/sessão em memória e `flutter_secure_storage`, limpa pilhas de navegação e alterna instantaneamente para uma **Tela Camuflada** (ex.: calculadora funcional ou guia neutro de receitas/clima) ou fecha/minimiza o app sem deixar rastro visual.
2. **Proteção contra Espionagem na Tela de Apps Recentes:**
   - **Android:** habilitar `WindowManager.LayoutParams.FLAG_SECURE` (opcionalmente configurável pela usuária) para impedir screenshots e exibir tela em branco no seletor de apps recentes.
   - **iOS:** exibir overlay neutro opaco no `AppLifecycleState.inactive` / `paused` para esconder a tela no App Switcher.
3. **Privacidade de Localização:**
   - Solicitar permissão apenas `WhenInUse` (nunca em segundo plano).
   - Se a usuária negar GPS, **não bloquear o mapa**: destacar o botão **"Marcar origem no mapa"** (funcionalidade adicionada hoje) e o seletor de município.
   - Nunca enviar coordenadas da usuária para o back-end `elas-por-elas`; o OSRM recebe apenas origem/destino no momento do cálculo de rota.
4. **Modo Offline de Emergência:**
   - Árvore de triagem (9 perguntas) embarcada localmente.
   - Cache local (`shared_preferences` ou banco local) da última lista carregada de `/unidades` e `/profissionais`, somado aos telefones oficiais (`190`, `180`, `188`) sempre clicáveis mesmo sem sinal de internet.
5. **Acessibilidade (WCAG AA / TalkBack / VoiceOver):**
   - Áreas de toque mínimas de `48x48 dp`, `Semantics` explícitos em ícones e marcadores de mapa, suporte a escalonamento de fonte (`textScaler`) sem quebra de layout.

---

## 8. Arquitetura Técnica Recomendada (Flutter & Dart)

Seguindo a arquitetura em camadas recomendada oficialmente pelo Flutter (**UI MVVM + Data Repository + Domain opcional**):

```text
lib/
├── main.dart
├── app.dart
├── data/
│   ├── models/                 # DTOs JSON (AuthDto, UnidadeDto, ProfissionalDto, MeuApoioDto, OsrmRouteDto)
│   ├── repositories/           # AuthRepository, SupportNetworkRepository, MySupportRepository, RoutingRepository, AdminUnitsRepository
│   └── services/               # ApiClient (JWT + 401), SecureSessionStorage, LocalCacheService, LocationService, OsrmService, LauncherService
├── domain/
│   ├── models/                 # Modelos imutáveis (UserSession, SupportUnit, VolunteerProfile, SavedSupportItem, RouteResult, TriageNode)
│   └── use_cases/              # TriageEngineUseCase, NearestUnitRouteUseCase, DistanceCalculator
└── ui/
    ├── core/
    │   ├── theme/              # AppColors, AppTypography, AppTheme (Material 3)
    │   ├── router/             # GoRouter com StatefulShellRoute e guards por role
    │   └── widgets/            # QuickExitButton, CamouflageScreen, EmergencyBanner, SaveSupportButton, ServiceCard
    └── features/
        ├── onboarding/         # Boas-vindas e escolha inicial
        ├── home/               # Hub central e passo a passo
        ├── triage/             # Árvore de decisão (9 perguntas) + resultados
        ├── map/                # Mapa interativo, filtros, origem manual, rotas OSRM
        ├── volunteers/         # Listagem, filtros e perfil da voluntária
        ├── my_support/         # Favoritos (Meu Apoio)
        ├── auth/               # Login, Cadastro Usuária, Cadastro Voluntária
        ├── volunteer_panel/    # Dashboard voluntária, edição de perfil, prévia, guias, conta
        ├── admin_panel/        # Dashboard ADMIN, lista/CRUD unidades, Map Picker
        ├── about/              # Quem Somos, limites da plataforma e FAQ
        └── chat/               # Roda de conversa anônima (Fase 2)
```

### Stack de Pacotes Sugerida (`pubspec.yaml`)
- **Navegação:** `go_router` (roteamento declarativo, deep links internos, redirecionamento `voltar` e guards por role `USER`/`VOLUNTARIA`/`ADMIN`).
- **Estado & DI:** `provider` + `ChangeNotifier` (alinhado ao MVVM oficial do Flutter, simples para a equipe acadêmica manter).
- **Rede:** `http` (ou `dio` com interceptor de Bearer Token e refresh/logout automático em `401`).
- **Armazenamento Seguro e Cache:** `flutter_secure_storage` (JWT/sessão) e `shared_preferences` (cache leve de unidades, flag de onboarding, preferências de privacidade).
- **Mapas e Localização:** `flutter_map` + `latlong2` (suporta tiles ArcGIS World Street Map / OSM sem exigir chave paga do Google Maps, renderiza polylines do OSRM e marcadores arrastáveis com facilidade) + `geolocator`.
- **Integrações Nativas:** `url_launcher` (`tel:`, `https://wa.me/55...`, `https://www.google.com/maps/dir/...`, Apple Maps).
- **Tipografia e Conectividade:** `google_fonts`, `connectivity_plus`, `intl`.
- **Qualidade/Testes:** `flutter_test`, `mockito` / `mocktail`, `integration_test`.

---

## 9. Gaps Identificados no Back-End (`elas-por-elas`)

Durante a análise do código-fonte do back-end e da web, foram identificadas lacunas importantes que impactam a evolução completa do app mobile:

| # | Gap / Necessidade | Situação Atual no Back-End | Impacto no Mobile | Prioridade |
|---|---|---|---|---|
| **G1** | **Listagem de voluntárias pendentes para `ADMIN`** | Existe `POST /profissionais/{id}/verificacao`, mas `GET /profissionais` só retorna perfis já verificados (`verificadoEm != null`). | O painel admin não consegue listar e aprovar cadastros de voluntárias em análise. | **Alta** |
| **G2** | **Refresh Token / Sessão Mobile** | JWT expira em 60 min fixos sem endpoint `/auth/refresh`. | Usuárias logadas (`USER`/`VOLUNTARIA`/`ADMIN`) serão desconectadas a cada 1 hora. | **Alta** |
| **G3** | **Troca e Recuperação de Senha** | `login.html` aponta para `esqueci-senha.html` (inexistente) e `painel.js` exibe aviso "ainda não disponível". | Fluxo de conta incompleto na aba Conta e no Login. | **Média** |
| **G4** | **Roda de Conversa Real-Time e Moderação** | 100% simulado no front (`chat.js`, `rodas-dados.js`, `painel.js`). Sem REST/WebSocket nem persistência de denúncias/turnos. | A funcionalidade "Roda de conversa" deve ficar para a Fase 2 após implementação no back-end. | **Média (Fase 2)** |
| **G5** | **Denúncia de Perfil de Voluntária** | Botão "Avisar a equipe" em `voluntarias.js` mostra apenas mensagem local estática. | Sem persistência de alertas para a administração. | **Baixa** |
| **G6** | **Edição completa de perfil da Usuária** | `PATCH /auth/me` altera apenas `cidadeUf` (não permite alterar `nome` ou excluir conta `USER`). | Limita autogestão de privacidade (LGPD) da usuária comum. | **Média** |
| **G7** | **Paginação e Filtro Geográfico na API** | `GET /unidades` e `GET /profissionais` retornam lista completa sem paginação nem filtro por raio/bbox. | Funciona bem para Pernambuco hoje (8+ unidades), mas exigirá paginação quando escalar. | **Baixa** |
| **G8** | **Configuração de ambiente / HTTPS** | API configurada para `localhost:8080` com CORS para porta `5500`. | Para testes em dispositivos físicos e produção mobile, será necessário deploy com HTTPS e domínio público (ou IP local em dev via `--dart-define`). | **Alta (Deploy)** |
