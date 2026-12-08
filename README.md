# Elas por Elas — Mobile (Flutter & Dart)

Aplicativo mobile multiplataforma (**Android** e **iOS**) do projeto **Elas por Elas**, voltado à prevenção e ao enfrentamento da violência contra a mulher em Pernambuco. Conecta mulheres à rede pública de apoio (delegacias especializadas, centros de referência, defensorias, saúde e assistência social) e a profissionais voluntárias verificadas.

## Ecossistema do Projeto

| Repositório | Stack | Papel |
|---|---|---|
| `elas-por-elas` ([Back-End](https://github.com/LuisdsSantos/Elas-por-Elas-Back)) | Java 21, Spring Boot 3.5, PostgreSQL, Flyway, JWT | API REST (`/api/v1/*`) |
| `Elas-por-Elas-2026` ([Front-End Web](https://github.com/LuisdsSantos/Elas-por-Elas-Front)) | HTML5, CSS3, JS Vanilla, Leaflet, OSRM | Aplicação Web de referência |
| **`Elas-por-Elas-Mobile`** (este repositório) | **Flutter & Dart** | **Aplicativo Mobile (Android / iOS)** |

## Documentação de Planejamento

- [**Levantamento Completo do Projeto (`docs/LEVANTAMENTO.md`)**](docs/LEVANTAMENTO.md): análise detalhada do back-end e front-end (incluindo as entregas de **08/12/2026**: seed V4 de pontos em Pernambuco, painel administrativo com map picker e traçado de rotas OSRM), contratos da API, identidade visual, requisitos de segurança/privacidade mobile, arquitetura Flutter recomendada e gaps de back-end.
- [**Backlog do Produto (`docs/BACKLOG.md`)**](docs/BACKLOG.md): 11 épicos, histórias de usuário detalhadas com critérios de aceite, prioridades, estimativas em Story Points, dependências de API e roadmap sugerido em sprints.

## Arquitetura Planejada

Seguindo as boas práticas oficiais do Flutter (**MVVM + Repository Pattern**):

```text
lib/
├── data/
│   ├── models/         # DTOs de entrada/saída da API e OSRM
│   ├── repositories/   # Fonte única de verdade, cache offline e adaptação
│   └── services/       # Cliente HTTP (JWT), Secure Storage, Geolocator, OSRM
├── domain/
│   ├── models/         # Modelos de domínio imutáveis
│   └── use_cases/      # Regras complexas (triagem, cálculo de rota/distância)
└── ui/
    ├── core/           # Tema Elas por Elas, Saída Rápida, widgets comuns, router
    └── features/       # Telas e ViewModels agrupados por funcionalidade
```

## Próximos Passos para Iniciar o Código Flutter

1. Instalar o SDK do **Flutter** (canal `stable`) e configurar Android Studio / Xcode.
2. Gerar a estrutura base do aplicativo neste repositório:
   ```bash
   flutter create --org br.com.redeapoio --project-name elas_por_elas_mobile --platforms android,ios .
   ```
3. Conectar ao repositório remoto no GitHub:
   ```bash
   git remote add origin https://github.com/LuisdsSantos/Elas-por-Elas-Mobile.git
   git push -u origin main
   ```
4. Subir a API local (`../elas-por-elas`) e executar o app apontando para o servidor:
   ```bash
   # Emulador Android
   flutter run --dart-define=API_URL=http://10.0.2.2:8080/api/v1

   # Simulador iOS
   flutter run --dart-define=API_URL=http://localhost:8080/api/v1
   ```
