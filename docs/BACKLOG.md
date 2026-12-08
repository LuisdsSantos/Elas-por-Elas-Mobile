# Product Backlog — Elas por Elas Mobile (Flutter & Dart)

> **Data de criação:** 08/12/2026  
> **Escopo:** Paridade completa com a versão Web (`Elas-por-Elas-2026`, incluindo as alterações de 08/12/2026: Painel Admin com Map Picker, Traçado de Rotas OSRM e Origem Manual no Mapa), integração total com a API (`elas-por-elas`, incluindo migration `V4__seed_unidades_apoio.sql`), além de requisitos nativos de segurança e privacidade mobile.

---

## Legenda

- **Prioridade:**
  - `P0 — MVP Crítico`: indispensável para a primeira entrega funcional para mulheres em busca de apoio.
  - `P1 — Essencial`: fecha a experiência completa de usuária cadastrada e voluntária.
  - `P2 — Gestão`: habilita a administração completa da rede pelo app (alinhado ao painel admin criado hoje).
  - `P3 — Evolução / Fase 2`: recursos dependentes de novos endpoints no back-end ou polimento avançado.
- **Estimativa:** Story Points (`1, 2, 3, 5, 8, 13`).
- **Status API:** `Pronta` (já existe em `elas-por-elas`) · `Externa` (OSRM/Tiles/Nativo) · `Pendente Back-End` (exige evolução em `elas-por-elas`).

---

## Visão Resumida dos Épicos

| Código | Épico | Prioridade | Histórias | Total SP |
|---|---|---|---|---|
| **EP-01** | Fundação do Projeto, Arquitetura e Design System | P0 | 6 | 21 |
| **EP-02** | Segurança, Privacidade, Saída Rápida e Emergência | P0 | 4 | 18 |
| **EP-03** | Onboarding, Hub Inicial e Institucional | P0 | 3 | 8 |
| **EP-04** | Triagem Guiada (Árvore de Decisão "Buscar Apoio") | P0 | 4 | 15 |
| **EP-05** | Mapa Interativo de Postos Próximos e Rotas OSRM *(08/12)* | P0 | 6 | 31 |
| **EP-06** | Rede de Profissionais Voluntárias | P0 | 3 | 13 |
| **EP-07** | Autenticação, Conta de Usuária e "Meu Apoio" | P1 | 5 | 18 |
| **EP-08** | Painel da Profissional Voluntária | P1 | 6 | 24 |
| **EP-09** | Painel Administrativo de Pontos de Apoio *(08/12)* | P2 | 5 | 24 |
| **EP-10** | Roda de Conversa Anônima e Moderação (Fase 2) | P3 | 4 | 26 |
| **EP-11** | Evoluções no Back-End, Qualidade, A11y e Publicação | P1–P3 | 6 | 26 |
| **Total** | | | **52** | **224 SP** |

---

## EP-01 — Fundação do Projeto, Arquitetura e Design System

### US-01.1 — Inicializar projeto Flutter e estrutura em camadas (MVVM + Repository)
- **Prioridade:** `P0` | **Estimativa:** `3 SP` | **API:** N/A
- **Descrição:** Como desenvolvedor, quero criar o projeto Flutter (`android` e `ios`) com a estrutura `data/`, `domain/` e `ui/` padronizada para garantir escalabilidade e manutenibilidade.
- **Critérios de Aceite:**
  - Projeto criado com `br.com.redeapoio.elasporelas` e Dart SDK atualizado.
  - Pastas `lib/data/{models,repositories,services}`, `lib/domain/{models,use_cases}`, `lib/ui/{core,features}` estruturadas.
  - Linter configurado (`flutter_lints`) e `dart analyze` passando sem warnings.
  - Suporte a configuração de ambiente via `--dart-define=API_URL=...` e `--dart-define=MOCK_MODE=false`.

### US-01.2 — Implementar Design System e migrar assets oficiais
- **Prioridade:** `P0` | **Estimativa:** `3 SP` | **API:** N/A
- **Descrição:** Como usuária, quero que o aplicativo mantenha a identidade visual acolhedora do Elas por Elas (cores coral/roxo, tipografia legível e ilustrações).
- **Critérios de Aceite:**
  - `AppTheme` (Material 3) com paleta oficial (`#D8735C`, `#B9553F`, `#A57BDB`, `#D4BDF0`, `#F1E8FC`, `#4A1D7E`, `#3B3B3B`) e cores semânticas das 5 categorias de posto e áreas profissionais.
  - Tipografia configurada com `Ubuntu` (títulos), `Poppins` (destaques/botões) e `Quicksand` (corpo).
  - Assets importados de `Elas-por-Elas-2026/assets/img/` registrados no `pubspec.yaml`.
  - Componentes base reutilizáveis: `PrimaryButton`, `OutlineButton`, `CoralButton`, `StatusBanner`, `EmptyStateView`, `ErrorRetryView`.

### US-01.3 — Criar cliente HTTP centralizado com autenticação JWT e tratamento de erros
- **Prioridade:** `P0` | **Estimativa:** `5 SP` | **API:** `Pronta`
- **Descrição:** Como sistema, preciso de um `ApiClient` centralizado que anexe o token Bearer automaticamente, interprete o padrão de erro do Spring Boot e trate expiração de sessão (`401`).
- **Critérios de Aceite:**
  - Envia `Authorization: Bearer <token>` quando houver sessão ativa válida.
  - Mapeia erros de rede (sem internet, timeout) para mensagens amigáveis em português.
  - Mapeia JSON `{ error, details, status }` do `ApiExceptionHandler` em `ApiException`.
  - Ao receber `401` em chamada autenticada, limpa sessão local e redireciona para a tela de Login com aviso "Sua sessão expirou. Entre novamente.".

### US-01.4 — Configurar armazenamento seguro de sessão (`flutter_secure_storage`)
- **Prioridade:** `P0` | **Estimativa:** `3 SP` | **API:** N/A
- **Descrição:** Como usuária autenticada, quero que meu token JWT e dados básicos de sessão fiquem criptografados no dispositivo e sejam apagados instantaneamente ao sair.
- **Critérios de Aceite:**
  - Persistência de `token`, `expiraEm` e `usuaria` (id, nome, email, cidadeUf, role) via Keychain (iOS) / Keystore (Android).
  - Verificação automática de expiração (`expiraEm > now`) ao restaurar sessão na inicialização do app.
  - Método `clearAll()` síncrono/rápido acionado no logout e na Saída Rápida.

### US-01.5 — Configurar navegação declarativa (`go_router`) com guards por perfil
- **Prioridade:** `P0` | **Estimativa:** `5 SP` | **API:** N/A
- **Descrição:** Como usuária, quero navegar entre abas principais (Início, Mapa, Voluntárias, Meu Apoio) e fluxos autenticados respeitando meu perfil (`USER`, `VOLUNTARIA`, `ADMIN`).
- **Critérios de Aceite:**
  - `StatefulShellRoute` preservando o estado das abas principais (ex.: posição no mapa não reseta ao trocar de aba).
  - Redirect guards: rota `/painel-voluntaria` exige `VOLUNTARIA`; rota `/painel-admin` exige `ADMIN`; rota `/meu-apoio` solicita login opcionalmente.
  - Suporte ao parâmetro `redirectTo` (equivalente ao `?voltar=` da web) após login.

### US-01.6 — Configurar cache local offline para unidades e profissionais
- **Prioridade:** `P0` | **Estimativa:** `2 SP` | **API:** `Pronta`
- **Descrição:** Como mulher sem conexão momentânea, quero consultar a última lista baixada de pontos de apoio e voluntárias caso esteja offline.
- **Critérios de Aceite:**
  - Ao carregar `/unidades` e `/profissionais` com sucesso, salva snapshot JSON com timestamp em cache local.
  - Sem internet, carrega o último cache com banner discreto "Exibindo dados salvos em DD/MM — conecte-se para atualizar".

---

## EP-02 — Segurança, Privacidade, Saída Rápida e Emergência

### US-02.1 — Implementar botão persistente de "Saída Rápida" e Tela Camuflada
- **Prioridade:** `P0` | **Estimativa:** `8 SP` | **API:** N/A
- **Descrição:** Como mulher em situação de risco, quero acionar uma Saída Rápida em qualquer tela para esconder imediatamente o conteúdo do app e limpar minha sessão.
- **Critérios de Aceite:**
  - Botão discreto "Saída rápida" acessível na AppBar ou botão flutuante em todas as telas sensíveis (Início, Triagem, Mapa, Voluntárias, Meu Apoio, Roda).
  - Ao tocar: limpa sessão segura (`SecureSessionStorage.clearAll()`), limpa estado sensível em memória e substitui toda a pilha de navegação por uma **Tela Camuflada** (ex.: Calculadora simples funcional).
  - Não permite retornar ao Elas por Elas pelo botão "Voltar" do Android após acionamento (exige fechamento/reabertura ou gesto secreto).

### US-02.2 — Proteger visualização do app na tela de apps recentes (Privacy Shield)
- **Prioridade:** `P0` | **Estimativa:** `3 SP` | **API:** N/A
- **Descrição:** Como usuária, quero que o conteúdo do aplicativo não apareça nas miniaturas de aplicativos abertos recentemente no meu celular.
- **Critérios de Aceite:**
  - No Android, opção ativada por padrão usando `FLAG_SECURE` na janela principal (bloqueia preview no Recents e capturas acidentais).
  - No iOS, overlay opaco neutro renderizado automaticamente quando `AppLifecycleState` entra em `inactive` ou `paused`.

### US-02.3 — Disponibilizar atalhos de emergência (190, 180 e 188) em 1 toque
- **Prioridade:** `P0` | **Estimativa:** `3 SP` | **API:** `Externa`
- **Descrição:** Como mulher em perigo imediato ou precisando de orientação urgente, quero discar `190`, `180` ou `188` rapidamente mesmo sem internet.
- **Critérios de Aceite:**
  - Faixa/card de emergência presente no Início, Triagem urgente, Mapa e Sobre.
  - Toque abre o discador nativo (`tel:190`, `tel:180`, `tel:188`) via `url_launcher`.
  - Funciona 100% offline.

### US-02.4 — Garantir privacidade na comunicação e ausência de coleta de relatos
- **Prioridade:** `P0` | **Estimativa:** `4 SP` | **API:** N/A
- **Descrição:** Como usuária, quero ter transparência sobre como minha localização e meus dados são tratados no app.
- **Critérios de Aceite:**
  - Explicação clara antes da solicitação de permissão de GPS ("Sua localização não é salva no Elas por Elas").
  - Opção explícita de recusar GPS e usar o app normalmente via seleção manual de município ou pin no mapa.
  - Nenhum log de analytics ou crash report captura coordenadas GPS, buscas ou respostas da triagem.

---

## EP-03 — Onboarding, Hub Inicial e Institucional

### US-03.1 — Criar tela de Boas-Vindas (Onboarding) sem barreira de login
- **Prioridade:** `P0` | **Estimativa:** `3 SP` | **API:** N/A
- **Descrição:** Como nova usuária, quero entender rapidamente a proposta do Elas por Elas e escolher entre "Quero buscar ajuda" (entrada direta) ou "Quero ser voluntária".
- **Critérios de Aceite:**
  - Exibe mensagem "Você não está sozinha nessa" e ilustração oficial.
  - Dois cards claros: **Quero buscar ajuda** (abre o Hub imediatamente sem login) e **Quero ser voluntária** (abre cadastro de voluntária) + link "Já tenho conta".
  - Flag salva localmente para que, nos próximos acessos, o app abra direto no Hub Inicial.

### US-03.2 — Implementar Hub Inicial ("Início") com os 4 caminhos e passo a passo
- **Prioridade:** `P0` | **Estimativa:** `3 SP` | **API:** N/A
- **Descrição:** Como mulher buscando apoio, quero uma tela inicial acolhedora com acesso rápido ao Formulário, Postos Próximos, Rede de Voluntárias e Meu Apoio.
- **Critérios de Aceite:**
  - Banner "Você está em um espaço seguro — Bem-vinda, como podemos te ajudar?".
  - Grid com os caminhos: **Formulário (Triagem)**, **Postos próximos (Mapa)**, **Rede de voluntárias** e **Roda de conversa** (com badge "Em breve" caso Fase 2 ainda não esteja conectada).
  - Carrossel horizontal "Passo a passo do formulário" (4 etapas) e seção "O que esperar do atendimento" (Gratuidade, Autonomia, Segurança).
  - Botão dinâmico no cabeçalho/drawer conforme role logada: "Entrar / Sou voluntária", "Meu apoio", "Painel da voluntária" ou "Painel admin".

### US-03.3 — Criar tela "Quem Somos", Limites da Plataforma e FAQ
- **Prioridade:** `P0` | **Estimativa:** `2 SP` | **API:** N/A
- **Descrição:** Como usuária, quero consultar informações sobre o projeto, seus limites e respostas às perguntas frequentes.
- **Critérios de Aceite:**
  - Conteúdo fiel ao `quem-somos.html`: por que existimos, o que fazemos, o que a plataforma **não** faz, princípios e créditos da equipe.
  - Seção FAQ expansível (Accordion) com comportamento de abrir um item por vez, igual à web.

---

## EP-04 — Triagem Guiada (Árvore de Decisão "Buscar Apoio")

### US-04.1 — Implementar motor da árvore de decisão (9 perguntas Sim/Não)
- **Prioridade:** `P0` | **Estimativa:** `5 SP` | **API:** N/A (Local)
- **Descrição:** Como usuária, quero responder perguntas simples de "Sim" ou "Não", uma de cada vez, sem precisar escrever relatos sobre o que vivi.
- **Critérios de Aceite:**
  - Reproduz exatamente os 9 nós de pergunta e 9 resultados definidos em `buscar.js` (`perigo`, `violencia`, `ocorrencia`, `acolhimento`, `direitos`, `emocional`, `renda`, `saude`, `trabalho`).
  - Barra de progresso proporcional ao caminho máximo (`9`), número da pergunta, texto principal e texto de ajuda acolhedor.
  - Botão **Voltar** (pilha de histórico) e **Recomeçar** com transições suaves.

### US-04.2 — Exibir orientação personalizada e destaque urgente (190)
- **Prioridade:** `P0` | **Estimativa:** `3 SP` | **API:** `Externa`
- **Descrição:** Como usuária que terminou a triagem, quero receber uma recomendação clara do melhor tipo de apoio e, se estiver em perigo agora, um alerta imediato para ligar 190.
- **Critérios de Aceite:**
  - Se resposta à pergunta 1 ("Você está em perigo agora?") for Sim, exibe card de alerta urgente com botão de destaque para discar `190` imediatamente.
  - Exibe título e explicação do resultado (`emergencia`, `delegacia`, `centro`, `juridico`, `psicologico`, `social`, `saudeMulher`, `carreira`, `geral`).
  - Permite voltar à última pergunta ou recomeçar.

### US-04.3 — Filtrar resultados da triagem por município e priorizar por bairro
- **Prioridade:** `P0` | **Estimativa:** `4 SP` | **API:** `Pronta` (`GET /unidades`, `GET /profissionais`)
- **Descrição:** Como usuária, quero informar meu município (e opcionalmente meu bairro) para ver os serviços públicos e voluntárias adequados à minha necessidade, com os do meu bairro primeiro.
- **Critérios de Aceite:**
  - Consome `GET /api/v1/unidades` e `GET /api/v1/profissionais` em paralelo e adapta para modelo unificado.
  - Filtra por município, tipos de serviço recomendados (`tipos`) e respeita lista de exclusão (`excluir`, ex.: não listar delegacia em resultado de acolhimento/jurídico).
  - Autocomplete de bairros para os municípios cadastrados em PE; serviços no bairro informado aparecem no topo da lista.
  - Se não houver resultado no município, exibe fallback orientando ligar para o `180`.

### US-04.4 — Renderizar cards de resultado com ações diretas (Ligar, WhatsApp, Detalhes, Salvar)
- **Prioridade:** `P0` | **Estimativa:** `3 SP` | **API:** `Pronta`
- **Descrição:** Como usuária, quero ver claramente se o serviço é público ou voluntária, suas modalidades, registro verificado e entrar em contato com um toque.
- **Critérios de Aceite:**
  - Exibe selo "Serviço público" ou "Voluntária", selo "Verificado", endereço ou "Atendimento à distância", modalidades e chips de serviços.
  - Seção expansível "Ver detalhes" com descrição, registro profissional (quando houver) e data de verificação (`dd/MM/yyyy`).
  - Ações: **Ligar** (`tel:`), **WhatsApp** (`https://wa.me/55...` se modalidade incluir `WHATSAPP`), **Ver no mapa** (se for unidade com lat/lng) e **Salvar em Meu apoio**.

---

## EP-05 — Mapa Interativo de Postos Próximos e Rotas OSRM *(Alinhado às alterações de 08/12/2026)*

### US-05.1 — Renderizar mapa nativo (`flutter_map`) com os pontos de apoio da API (seed V4+)
- **Prioridade:** `P0` | **Estimativa:** `5 SP` | **API:** `Pronta` (`GET /unidades`) + `Externa` (Tiles)
- **Descrição:** Como usuária, quero visualizar no mapa todos os postos públicos com coordenadas cadastradas (incluindo os 8 pontos iniciais de Pernambuco da migration V4) diferenciados por cor e ícone.
- **Critérios de Aceite:**
  - Mapa centralizado inicialmente em Recife/PE (`-8.0476, -34.8770`, zoom 13), usando tiles ArcGIS World Street Map (ou OSM) sem dependência de chave paga.
  - Filtra apenas unidades com `latitude != null && longitude != null`.
  - Pins estilizados por categoria (`DELEGACIA`, `CENTRO_REFERENCIA`, `DEFENSORIA`, `SAUDE`, `ASSISTENCIA`) com destaque visual quando selecionado + legenda acessível.

### US-05.2 — Implementar busca, filtro por município/categoria e lista deslizável ordenada por distância
- **Prioridade:** `P0` | **Estimativa:** `5 SP` | **API:** `Pronta`
- **Descrição:** Como usuária, quero filtrar os postos por texto, município e categoria, vendo uma lista ordenada pela proximidade em relação à minha origem (ou centro do mapa).
- **Critérios de Aceite:**
  - Chips horizontais de categoria ("Todos" + 5 categorias), campo de busca por nome/bairro/município e seletor de município dinâmico.
  - `DraggableScrollableSheet` exibindo contador ("X postos") e lista ordenada via fórmula de Haversine (formatada em `m` quando `< 1 km` e `km` com vírgula decimal).
  - Tocar em um item da lista centraliza o mapa (`flyTo`) no marcador e abre o card/bottom sheet do posto; tocar no pin destaca o item.
  - Reenquadramento automático (`fitBounds`) ao alterar filtro de categoria ou município.

### US-05.3 — Implementar geolocalização (GPS) opcional e modo "Marcar origem no mapa" com pin arrastável
- **Prioridade:** `P0` | **Estimativa:** `5 SP` | **API:** `Externa` (`geolocator`)
- **Descrição:** Como usuária, quero poder usar meu GPS ou, se preferir privacidade (ou o GPS falhar), tocar em qualquer lugar do mapa para marcar e arrastar meu ponto de partida.
- **Critérios de Aceite:**
  - Botão **"Minha localização"** solicita permissão `WhenInUse`; em sucesso posiciona pin azul e atualiza distâncias.
  - Em caso de permissão negada ou GPS desligado, mostra mensagem orientando usar **"Marcar origem no mapa"** (nunca bloqueia o uso).
  - Modo **"Marcar origem no mapa"** ativa banner instrucional; ao tocar no mapa, posiciona o pin de origem (que pode ser reposicionado por toque longo/arraste), atualizando distâncias e recalculando automaticamente a rota ativa se houver.

### US-05.4 — Implementar traçado de rota pelas ruas via OSRM (Carro e A pé) com fallback
- **Prioridade:** `P0` | **Estimativa:** `8 SP` | **API:** `Externa` (OSRM)
- **Descrição:** Como usuária, quero traçar a rota pelas ruas até qualquer ponto de apoio escolhendo entre "Carro" e "A pé", vendo o trajeto desenhado no mapa com distância e tempo estimado.
- **Critérios de Aceite:**
  - Integração com OSRM seguindo a mesma estratégia de resiliência da web (timeout 8s):
    - **Carro (`driving`):** `router.project-osrm.org` → fallback `routing.openstreetmap.de/routed-car`.
    - **A pé (`foot`):** `routing.openstreetmap.de/routed-foot` → fallback `router.project-osrm.org` com estimativa `distancia / 1.25`.
  - Controle de concorrência (descarta respostas obsoletas caso a usuária troque de destino ou modo rapidamente).
  - Desenha polyline com contorno branco + linha principal (`#4A1D7E` para carro, `#B9553F` pontilhada para a pé) e ajusta o enquadramento do mapa para mostrar origem e destino.
  - Fallback gracioso: se OSRM falhar/estiver offline, desenha linha reta tracejada, informa distância em linha reta e sugere abrir no app externo de mapas.

### US-05.5 — Implementar ação "Rota até o mais próximo" e Card Flutuante de Rota
- **Prioridade:** `P0` | **Estimativa:** `5 SP` | **API:** `Externa`
- **Descrição:** Como mulher com urgência, quero tocar em "Rota até o mais próximo" para traçar imediatamente o caminho até o posto mais perto considerando os filtros atuais.
- **Critérios de Aceite:**
  - Se ainda não houver origem definida, tenta obter GPS; se indisponível, ativa o modo "Marcar origem no mapa" e traça a rota assim que a usuária tocar no mapa.
  - Card flutuante exibe: badge ("Ponto mais próximo" ou "Rota no mapa"), nome do posto, métricas formatadas (`1,4 km · ~18 min a pé`), seletor rápido **Carro / A pé**, botão **Limpar rota** e botão **Abrir no Maps** (deep link para Google Maps / Apple Maps com origem, destino e modo de deslocamento).

### US-05.6 — Criar Bottom Sheet de detalhes do posto no mapa
- **Prioridade:** `P0` | **Estimativa:** `3 SP` | **API:** `Pronta`
- **Descrição:** Como usuária, ao tocar em um marcador ou item da lista do mapa, quero ver endereço, horário, serviços oferecidos e agir rapidamente.
- **Critérios de Aceite:**
  - Exibe badge da categoria, nome, endereço + bairro + município, horário de funcionamento, serviços vinculados e botão **Ligar**, **Traçar rota**, **Abrir no Maps** e **Salvar em Meu apoio**.

---

## EP-06 — Rede de Profissionais Voluntárias

### US-06.1 — Listar profissionais voluntárias verificadas com filtros combinados
- **Prioridade:** `P0` | **Estimativa:** `5 SP` | **API:** `Pronta` (`GET /profissionais`)
- **Descrição:** Como usuária, quero encontrar psicólogas, advogadas, assistentes sociais e outras profissionais voluntárias verificadas filtrando por área, município, modalidade e busca livre.
- **Critérios de Aceite:**
  - Consome `GET /api/v1/profissionais` e exibe contadores de profissionais e áreas disponíveis.
  - Filtros combináveis: chips de área (`PSICOLOGIA`, `DIREITO`, `SERVICO_SOCIAL`, `SAUDE`, `CARREIRA`), busca textual (nome, profissão, bio, serviços), município e modalidade (`PRESENCIAL`, `ONLINE`, `TELEFONE`, `WHATSAPP`).
  - Card exibe avatar com iniciais e cor da área, nome, profissão + registro profissional, selo de verificação, bio resumida, modalidades, município e disponibilidade.
  - Estados vazios acolhedores indicando o `180`.

### US-06.2 — Criar tela/modal de perfil completo da voluntária
- **Prioridade:** `P0` | **Estimativa:** `5 SP` | **API:** `Pronta`
- **Descrição:** Como usuária, quero ler o perfil completo de uma voluntária e orientações de segurança antes de iniciar o primeiro contato.
- **Critérios de Aceite:**
  - Exibe cabeçalho com avatar, área, nome, profissão, registro e data de verificação ("Registro verificado pela equipe em DD/MM/AAAA").
  - Exibe seção "Sobre" (bio completa), chips "Como pode te ajudar", modalidades, disponibilidade e local ("Atendimento à distância" ou endereço).
  - Caixa destacada **"Antes do primeiro contato"** (diga que encontrou pelo Elas por Elas; não precisa contar sua história de início; atendimento 100% gratuito).
  - Botões de ação: **WhatsApp**, **Ligar** e **Salvar em Meu apoio**.

### US-06.3 — Implementar ação "Algo errado com este perfil? Avisar a equipe"
- **Prioridade:** `P1` | **Estimativa:** `3 SP` | **API:** `Pendente Back-End` *(Gap G5 — fallback inicial com confirmação/e-mail ou fila)*
- **Descrição:** Como usuária, quero sinalizar caso alguma voluntária cobre pelo atendimento ou tenha dados incorretos.
- **Critérios de Aceite:**
  - Fluxo de confirmação simples com motivos opcionais.
  - Enquanto o endpoint dedicado não existir no back-end, exibir feedback claro ou abrir canal seguro de reporte configurado.

---

## EP-07 — Autenticação, Conta de Usuária e "Meu Apoio"

### US-07.1 — Implementar tela de Login unificado com redirecionamento por role
- **Prioridade:** `P1` | **Estimativa:** `5 SP` | **API:** `Pronta` (`POST /auth/login`)
- **Descrição:** Como usuária, voluntária ou administradora, quero entrar com e-mail e senha e ser direcionada automaticamente para a área correspondente ao meu perfil.
- **Critérios de Aceite:**
  - Validação em tempo real de e-mail e campo senha (com botão mostrar/ocultar senha).
  - Mensagem amigável para erro `401` ("E-mail ou senha incorretos.") e erro de rede.
  - Redirecionamento automático: se houver `redirectTo`, retorna à tela anterior; senão `ADMIN` → Painel Admin, `USER` → Meu Apoio, `VOLUNTARIA` → Painel da Voluntária.
  - Lembrete claro na tela de que quem busca apoio não precisa de conta ("Acessar direto sem conta").

### US-07.2 — Implementar Cadastro de Usuária Comum (`USER`)
- **Prioridade:** `P1` | **Estimativa:** `3 SP` | **API:** `Pronta` (`POST /auth/cadastro`)
- **Descrição:** Como mulher que busca apoio, quero criar uma conta simples (sem documentos) para guardar meus serviços favoritos em Meu Apoio.
- **Critérios de Aceite:**
  - Campos: Nome (mín. 3 caracteres), E-mail válido, Município de PE (opcional, enviado como `"<Municipio>, PE"`), Senha (mín. 8 caracteres com letras e números) e Confirmar Senha.
  - Ao concluir, salva sessão automaticamente e navega para `Meu Apoio` (ou `redirectTo`).

### US-07.3 — Implementar tela "Meu Apoio" (listagem e remoção de favoritos)
- **Prioridade:** `P1` | **Estimativa:** `4 SP` | **API:** `Pronta` (`GET /meu-apoio`, `DELETE /meu-apoio/{id}`)
- **Descrição:** Como usuária logada, quero acessar rapidamente os serviços públicos e voluntárias que salvei e remover itens quando não precisar mais.
- **Critérios de Aceite:**
  - Cruza itens de `GET /api/v1/meu-apoio` com detalhes de unidades/profissionais para exibir endereço, modalidades e botão Ligar/WhatsApp.
  - Se um item salvo não estiver mais ativo/disponível na lista pública, exibe aviso claro permitindo removê-lo.
  - Estado vazio com botões diretos para "Buscar apoio" e "Ver mapa".
  - Se visitante não logada acessar a aba, exibe tela convidativa explicando o benefício e botões "Entrar" / "Criar conta".

### US-07.4 — Sincronizar botão "Salvar em Meu Apoio" entre Triagem, Mapa e Voluntárias
- **Prioridade:** `P1` | **Estimativa:** `4 SP` | **API:** `Pronta` (`POST/DELETE /meu-apoio`)
- **Descrição:** Como usuária, quero favoritar ou desfavoritar qualquer unidade ou profissional e ver o estado atualizado instantaneamente em todas as telas do app.
- **Critérios de Aceite:**
  - Estado reativo compartilhado (`MySupportRepository` / `ChangeNotifier`) mapeando `alvoId -> meuApoioId`.
  - Se visitante tocar em "Salvar em Meu apoio", redireciona para Login passando `redirectTo` para voltar à mesma tela após autenticar.
  - Feedback visual imediato (ícone preenchido + texto "Salvo em Meu apoio") com tratamento de erro e rollback otimista.

### US-07.5 — Permitir atualização de município e logout da usuária comum
- **Prioridade:** `P1` | **Estimativa:** `2 SP` | **API:** `Pronta` (`GET/PATCH /auth/me`)
- **Descrição:** Como usuária logada, quero visualizar meus dados básicos, atualizar meu município e encerrar minha sessão com segurança.
- **Critérios de Aceite:**
  - Atualiza `cidadeUf` via `PATCH /api/v1/auth/me`.
  - Botão "Sair" limpa `SecureSessionStorage` e estado de favoritos em memória.

---

## EP-08 — Painel da Profissional Voluntária

### US-08.1 — Implementar Cadastro Unificado de Profissional Voluntária
- **Prioridade:** `P1` | **Estimativa:** `5 SP` | **API:** `Pronta` (`POST /auth/cadastro-voluntaria`)
- **Descrição:** Como profissional (psicóloga, advogada, assistente social, saúde etc.), quero me cadastrar informando minha área e registro profissional para integrar a rede voluntária.
- **Critérios de Aceite:**
  - Campos: Nome completo, E-mail, Telefone de contato (máscara `(00) 00000-0000`, mín. 10 dígitos), Área de atuação (`PSICOLOGIA`, `DIREITO`, `SERVICO_SOCIAL`, `SAUDE`, `CARREIRA`, `OUTRA`), Registro profissional, Senha e Confirmação.
  - Salva sessão retornada em `resposta.auth` e direciona ao Painel da Voluntária exibindo banner `EM_ANALISE`.

### US-08.2 — Criar Dashboard da Voluntária (Status de Verificação e Checklist de Perfil)
- **Prioridade:** `P1` | **Estimativa:** `4 SP` | **API:** `Pronta` (`GET /profissionais/me`)
- **Descrição:** Como voluntária, quero acompanhar se meu registro já foi aprovado pela equipe e o quanto falta para completar meu perfil.
- **Critérios de Aceite:**
  - Banner de status: `EM_ANALISE` ("Seu cadastro está em análise...") vs `APROVADA` ("Perfil verificado e publicado — Registro X verificado em DD/MM/AAAA").
  - Barra de progresso (0% a 100%) e checklist interativo dos 5 critérios: bio ≥ 60 caracteres, serviços selecionados, modalidades selecionadas, dias/horários preenchidos e telefone informado.

### US-08.3 — Implementar controle de disponibilidade (Aceitando contatos / Em pausa)
- **Prioridade:** `P1` | **Estimativa:** `3 SP` | **API:** `Pronta` (`PATCH /profissionais/me/disponibilidade`)
- **Descrição:** Como voluntária, quero pausar meu perfil quando estiver sem agenda e reativá-lo quando puder voltar a acolher.
- **Critérios de Aceite:**
  - Switch conectado a `PATCH /api/v1/profissionais/me/disponibilidade` (`{"disponivel": bool}`).
  - Estado de loading no controle e rollback com mensagem de erro caso a requisição falhe.
  - Atualiza imediatamente o texto explicativo e a prévia do card.

### US-08.4 — Implementar edição completa do perfil profissional com prévia em tempo real
- **Prioridade:** `P1` | **Estimativa:** `6 SP` | **API:** `Pronta` (`PUT /profissionais/me`)
- **Descrição:** Como voluntária, quero editar minha apresentação, serviços, modalidades, horários, local de atendimento e visualizar como meu card aparecerá para as mulheres.
- **Critérios de Aceite:**
  - Campos editáveis alinhados a `ProfissionalDtos.Request`: profissão, registro, biografia (com contador de caracteres), serviços (`TIPOS_SERVICO` exceto `DELEGACIA`), modalidades (chips), disponibilidade, telefone, município, bairro e endereço (exibido condicionalmente quando `PRESENCIAL` estiver marcado).
  - Prévia ao vivo do `VolunteerCard` atualizada conforme a edição.
  - Salva via `PUT /api/v1/profissionais/me` e recalcula progresso do checklist.

### US-08.5 — Disponibilizar aba "Materiais e Guias" para voluntárias (Offline)
- **Prioridade:** `P1` | **Estimativa:** `3 SP` | **API:** N/A (Local)
- **Descrição:** Como voluntária, quero consultar os 5 guias de boas práticas (Primeiro acolhimento, Encaminhar para a rede, Código de conduta, Moderar a roda e Cuidando de quem cuida) diretamente no app.
- **Critérios de Aceite:**
  - Cards coloridos com os 5 guias oficiais extraídos de `painel.js`.
  - Leitura em tela dedicada / bottom sheet acessível e 100% disponível offline.

### US-08.6 — Implementar aba "Conta" com desativação segura do perfil
- **Prioridade:** `P1` | **Estimativa:** `3 SP` | **API:** `Pronta` (`DELETE /profissionais/me`)
- **Descrição:** Como voluntária, quero poder desativar meu perfil da rede quando não puder mais participar.
- **Critérios de Aceite:**
  - Dialog de confirmação explicando que o perfil sai da busca imediatamente e a sessão será encerrada.
  - Executa `DELETE /api/v1/profissionais/me`, limpa sessão segura e retorna ao Início.
  - Seção de troca de senha preparada (com aviso claro enquanto endpoint não for criado no back-end — Gap G3).

---

## EP-09 — Painel Administrativo de Pontos de Apoio *(Alinhado às alterações de 08/12/2026)*

### US-09.1 — Criar Dashboard Administrativo com métricas e controle de acesso `ROLE_ADMIN`
- **Prioridade:** `P2` | **Estimativa:** `4 SP` | **API:** `Pronta` (`GET /unidades`, `GET /tipos-servico`)
- **Descrição:** Como administradora, quero acessar um painel exclusivo para visualizar os indicadores da rede de pontos de apoio.
- **Critérios de Aceite:**
  - Bloqueio automático caso usuário não possua `role == 'ADMIN'`, oferecendo opção de trocar de conta ou voltar ao mapa.
  - Cards de KPIs calculados em tempo real: **Total cadastrados**, **Visíveis no mapa** (com lat/lng) e **Municípios atendidos**.
  - Pull-to-refresh para recarregar unidades e tipos de serviço.

### US-09.2 — Implementar listagem, busca e filtro de pontos de apoio no Admin
- **Prioridade:** `P2` | **Estimativa:** `4 SP` | **API:** `Pronta` (`GET /unidades`)
- **Descrição:** Como administradora, quero buscar e filtrar os pontos cadastrados para identificar rapidamente quais têm coordenadas no mapa e editá-los.
- **Critérios de Aceite:**
  - Busca instantânea (sem acento/case-insensitive) por nome, bairro, município ou endereço + filtro por categoria.
  - Cada item exibe badge colorido da categoria, indicador de geolocalização ("No mapa (lat, lng)" vs "Sem coordenadas no mapa"), endereço, telefone, horário, tags de serviços e ações **Editar** e **Excluir**.

### US-09.3 — Implementar formulário de Cadastro e Edição de Pontos de Apoio
- **Prioridade:** `P2` | **Estimativa:** `6 SP` | **API:** `Pronta` (`POST /unidades`, `PUT /unidades/{id}`, `GET /tipos-servico`)
- **Descrição:** Como administradora, quero cadastrar novos pontos de apoio ou editar unidades existentes diretamente pelo aplicativo.
- **Critérios de Aceite:**
  - Seções organizadas igual ao `admin.html`: Identificação (nome obrigatório ≥ 3 chars, categoria obrigatória, horário, descrição), Endereço e Contato (município obrigatório com sugestões de PE, bairro com sugestões dinâmicas, endereço, telefone com máscara, site oficial opcional), Atendimento e Serviços (chips de modalidades padrão `PRESENCIAL`/`TELEFONE` e checkboxes carregados de `GET /api/v1/tipos-servico`).
  - Reaproveita a mesma tela em modo "Criar" e "Editar" (pré-preenchendo todos os campos, serviços e coordenadas).
  - Ao salvar com sucesso, recarrega a lista, atualiza o cache público do mapa e exibe confirmação com atalho para "Ver no mapa".

### US-09.4 — Implementar Map Picker interativo no formulário Admin
- **Prioridade:** `P2` | **Estimativa:** `7 SP` | **API:** `Externa` (`flutter_map`)
- **Descrição:** Como administradora, quero tocar no mapa ou arrastar um marcador para definir latitude e longitude do ponto de apoio sem precisar digitar coordenadas manualmente.
- **Critérios de Aceite:**
  - Mapa interativo centralizado em PE (ou na coordenada existente em modo edição), com modo expandido em tela cheia para maior precisão no toque mobile.
  - Toque no mapa posiciona/move o marcador e preenche os campos Latitude e Longitude com 6 casas decimais.
  - Digitação manual válida em Latitude (`[-90, 90]`) e Longitude (`[-180, 180]`) move o marcador e centraliza o mapa automaticamente.
  - Validação impedindo enviar apenas um dos campos (ambos preenchidos ou ambos vazios) + botão **"Limpar pin"**.

### US-09.5 — Implementar exclusão confirmada de ponto de apoio
- **Prioridade:** `P2` | **Estimativa:** `3 SP` | **API:** `Pronta` (`DELETE /unidades/{id}`)
- **Descrição:** Como administradora, quero excluir um ponto de apoio inválido ou desativado com confirmação explícita para evitar remoções acidentais.
- **Critérios de Aceite:**
  - Modal de confirmação citando o nome da unidade e alertando que será removida da busca e do mapa.
  - Executa `DELETE /api/v1/unidades/{id}`, recarrega a lista/métricas e exibe feedback de sucesso (ou erro se falhar).

---

## EP-10 — Roda de Conversa Anônima e Moderação *(Fase 2 — Dependente de Back-End Real-Time)*

### US-10.1 — Implementar entrada anônima na Roda de Conversa com validação anti-PII
- **Prioridade:** `P3` | **Estimativa:** `5 SP` | **API:** `Pendente Back-End` *(Gap G4)*
- **Descrição:** Como usuária, quero entrar na roda de conversa usando apenas um apelido e concordando com os combinados de segurança.
- **Critérios de Aceite:**
  - Sugestões aleatórias de apelidos (Girassol, Margarida, Lótus etc.) + validação bloqueando telefones, e-mails, CPFs, números longos e nomes reservados ("Moderação").
  - Checkbox obrigatório de aceite dos combinados.

### US-10.2 — Implementar salas temáticas em tempo real com proteção contra PII e sinais de risco
- **Prioridade:** `P3` | **Estimativa:** `10 SP` | **API:** `Pendente Back-End` *(Gap G4)*
- **Descrição:** Como participante, quero trocar mensagens nas 4 rodas (Acolhimento, Recomeços, Mães, Autoestima) com proteção automática contra vazamento de dados pessoais e apoio imediato em risco.
- **Critérios de Aceite:**
  - Conexão WebSocket/STOMP (ou SSE) com as 4 salas.
  - Bloqueio preventivo no cliente (e servidor) ao detectar telefone, e-mail, CPF ou endereço na mensagem.
  - Detecção de sinais de perigo imediato (banner urgente `190` + Saída Rápida) e risco à vida (banner urgente `188` CVV + resposta automática acolhedora).
  - Respostas rápidas acolhedoras, reação "💜 Apoiar" e ação "Denunciar" (oculta localmente e envia à fila de moderação).

### US-10.3 — Implementar moderação ao vivo das rodas no Painel da Voluntária
- **Prioridade:** `P3` | **Estimativa:** `6 SP` | **API:** `Pendente Back-End` *(Gap G4)*
- **Descrição:** Como voluntária moderadora, quero acompanhar alertas de risco, revisar denúncias, remover mensagens violadoras e responder como Moderação.
- **Critérios de Aceite:**
  - Aba "Rodas ao vivo" com badge de alerta de risco, templates rápidos de moderação, ações "Marcar como acompanhado", "Remover mensagem" e "Pausar participante por 24h".
  - Fila de denúncias com decisão ("Remover", "Remover e pausar", "Manter").

### US-10.4 — Implementar escala de turnos de moderação
- **Prioridade:** `P3` | **Estimativa:** `5 SP` | **API:** `Pendente Back-End` *(Gap G4)*
- **Descrição:** Como voluntária, quero assumir ou sair de turnos semanais de moderação para ajudar a manter as rodas seguras.
- **Critérios de Aceite:**
  - Visualização da grade semanal com vagas (`ocupadas/vagas`), resumo do próximo turno no Dashboard e botões "Assumir turno" / "Sair do turno".

---

## EP-11 — Evoluções no Back-End, Qualidade, Acessibilidade e Publicação

### US-11.1 — [Back-End Enabler] Criar endpoint Admin para listar e aprovar voluntárias pendentes
- **Prioridade:** `P1` | **Estimativa:** `5 SP` | **API:** `Pendente Back-End` *(Gap G1)*
- **Descrição:** Como administradora, quero listar perfis `EM_ANALISE` no painel admin do app e aprová-los em 1 toque chamando `POST /api/v1/profissionais/{id}/verificacao`.
- **Critérios de Aceite:**
  - Novo endpoint `GET /api/v1/profissionais/pendentes` (ou filtro `status` restrito a `ADMIN`) em `elas-por-elas`.
  - Nova aba "Voluntárias" no Painel Admin mobile para revisar registro profissional e aprovar/rejeitar.

### US-11.2 — [Back-End Enabler] Implementar Refresh Token e Troca/Recuperação de Senha
- **Prioridade:** `P1` | **Estimativa:** `5 SP` | **API:** `Pendente Back-End` *(Gaps G2 e G3)*
- **Descrição:** Como usuária mobile, quero permanecer conectada com segurança sem expiração abrupta a cada 60 minutos e poder alterar ou recuperar minha senha.
- **Critérios de Aceite:**
  - Endpoint `POST /api/v1/auth/refresh` integrado ao interceptor do `ApiClient` no Flutter.
  - Endpoints de alteração de senha autenticada e recuperação via e-mail.

### US-11.3 — Implementar suíte de testes automatizados (Unitários e Widget Tests)
- **Prioridade:** `P0` | **Estimativa:** `5 SP` | **API:** N/A
- **Descrição:** Como equipe, queremos cobertura automatizada dos fluxos críticos (triagem, cálculo Haversine/OSRM, auth/guards, favoritos, admin CRUD e Saída Rápida).
- **Critérios de Aceite:**
  - Testes unitários para `TriageEngineUseCase`, `DistanceCalculator`, `OsrmService` (incluindo fallbacks), `AuthRepository` e ViewModels.
  - Widget tests para Triagem, Login/Cadastros, Saída Rápida e Formulário Admin.
  - Pipeline CI (GitHub Actions) rodando `dart analyze` e `flutter test` a cada Pull Request.

### US-11.4 — Realizar auditoria de acessibilidade (WCAG AA / TalkBack / VoiceOver)
- **Prioridade:** `P1` | **Estimativa:** `4 SP` | **API:** N/A
- **Descrição:** Como mulher com deficiência visual ou baixa visão, quero usar todas as telas do Elas por Elas com leitor de tela e fontes ampliadas sem perda de funcionalidade.
- **Critérios de Aceite:**
  - Contraste ≥ 4.5:1 em textos, `Semantics` claros em ícones, pins de mapa e botão de Saída Rápida.
  - Layout sem overflow com fonte do sistema ampliada em 200%.

### US-11.5 — Configurar identidade nativa (Ícone do App, Splash Screen e Deep Links)
- **Prioridade:** `P1` | **Estimativa:** `3 SP` | **API:** N/A
- **Descrição:** Como usuária, quero instalar o aplicativo com ícone e splash screen profissionais (e futura opção de ícone discreto).
- **Critérios de Aceite:**
  - Ícones adaptativos Android (`mipmap`) e iOS (`AppIcon`) gerados a partir da marca oficial.
  - Permissões declaradas corretamente em `AndroidManifest.xml` (`INTERNET`, `ACCESS_FINE_LOCATION`, `ACCESS_COARSE_LOCATION`, queries para `tel:` e `https:`) e `Info.plist` (`NSLocationWhenInUseUsageDescription`, `LSApplicationQueriesSchemes` para `tel`, `whatsapp`, `comgooglemaps`).

### US-11.6 — Preparar builds de distribuição e deploy de produção da API
- **Prioridade:** `P2` | **Estimativa:** `4 SP` | **API:** `Pendente Back-End` *(Gap G8)*
- **Descrição:** Como equipe, queremos publicar o back-end com HTTPS e gerar artefatos assinados de teste (APK/AAB e TestFlight) para validação com usuárias.
- **Critérios de Aceite:**
  - Back-end publicado em HTTPS com banco PostgreSQL gerenciado e migration V4 aplicada.
  - Builds de homologação (`staging`) e produção (`prod`) configuráveis via `--dart-define`.

---

## Roadmap Sugerido por Sprints (Sprints de 2 semanas)

| Sprint | Foco da Entrega | Histórias Principais | Marco / Entregável |
|---|---|---|---|
| **Sprint 1** | Fundação + Segurança Core | EP-01 (US-01.1 a US-01.6) + EP-02 (US-02.1 a US-02.4) | App base compilando Android/iOS, tema oficial, cliente JWT, cache offline, Saída Rápida + Tela Camuflada e atalhos 190/180/188 |
| **Sprint 2** | Jornada da Mulher (Onboarding + Triagem + Voluntárias) | EP-03 (US-03.1 a US-03.3) + EP-04 (US-04.1 a US-04.4) + EP-06 (US-06.1, US-06.2) | Fluxo completo sem login: boas-vindas, árvore de 9 perguntas, resultados reais da API e diretório de voluntárias |
| **Sprint 3** | Mapa de Postos Próximos + Rotas OSRM *(08/12)* | EP-05 (US-05.1 a US-05.6) | **Release Alpha (MVP Público):** mapa com seed V4, filtros, GPS, marcar origem no mapa, rota OSRM carro/a pé e rota até o mais próximo |
| **Sprint 4** | Contas, Meu Apoio e Painel da Voluntária | EP-07 (US-07.1 a US-07.5) + EP-08 (US-08.1 a US-08.6) | Login/cadastros com guards por role, favoritos sincronizados e gestão completa do perfil da voluntária |
| **Sprint 5** | Painel Admin Mobile *(08/12)* + Qualidade | EP-09 (US-09.1 a US-09.5) + US-11.1, US-11.3, US-11.4, US-11.5 | **Release Beta:** CRUD completo de unidades com Map Picker no app, aprovação de voluntárias, testes e auditoria a11y |
| **Sprint 6** | Evolução Fase 2 & Publicação | US-11.2, US-11.6 + EP-10 (US-10.1 a US-10.4, conforme prontidão do back-end) | **Release 1.0:** refresh token, recuperação de senha, deploy HTTPS e Roda de Conversa em tempo real |
