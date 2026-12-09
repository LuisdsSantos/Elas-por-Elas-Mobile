# Guia de Deploy da API e Publicação Mobile (US-11.5 e US-11.6)

Este documento reúne o passo a passo para publicar o back-end `Elas-por-Elas-Back` em HTTPS e gerar builds de homologação (`staging`) e produção (`prod`) do aplicativo `Elas-por-Elas-Mobile`.

---

## 1. Publicação do Back-End em HTTPS (`Elas-por-Elas-Back`)

### Requisitos mínimos
- **Java 21** + **PostgreSQL 15+** gerenciado (ex.: Neon, Supabase, Render, Railway ou Cloud SQL) com extensão `pgcrypto`.
- **Migrations Flyway aplicadas automaticamente na subida:**
  - `V1__criar_estrutura_inicial.sql`
  - `V2__criar_vinculo_profissional_unidade.sql`
  - `V3__integracao_frontend.sql`
  - `V4__seed_unidades_apoio.sql` (8 pontos de apoio reais de Pernambuco)
  - `V5__rodas_conversa_e_turnos.sql` (Roda de Conversa anônima, denúncias e turnos de moderação)

### Variáveis de ambiente obrigatórias em produção
```bash
SPRING_DATASOURCE_URL=jdbc:postgresql://<host>:5432/<banco>?sslmode=require
SPRING_DATASOURCE_USERNAME=<usuario>
SPRING_DATASOURCE_PASSWORD=<senha-forte>
JWT_SECRET=<chave-base64-com-minimo-32-bytes>
APP_JWT_EXPIRATION_MINUTES=60
APP_CORS_ALLOWED_ORIGINS=https://elasporelas.org.br,https://www.elasporelas.org.br
```

> **Dica para gerar `JWT_SECRET` seguro:**
> ```bash
> openssl rand -base64 48
> ```

### Verificação pós-deploy
```bash
curl -sS https://SEU-DOMINIO/api/v1/health
curl -sS https://SEU-DOMINIO/api/v1/unidades | head -c 300
```

---

## 2. Variáveis `--dart-define` do Aplicativo Mobile

O aplicativo lê sua configuração de ambiente em tempo de compilação em `lib/core/config/app_config.dart`:

| Parâmetro | Valores | Descrição |
|---|---|---|
| `APP_ENV` | `dev`, `staging`, `prod` | Define o preset de ambiente |
| `API_URL` | `https://.../api/v1` | Sobrescreve explicitamente a URL base da API |
| `MOCK_MODE` | `false` / `true` | Ativa fallback simulado quando necessário |

### Executar em desenvolvimento apontando para Staging/Produção
```bash
flutter run \
  --dart-define=APP_ENV=staging \
  --dart-define=API_URL=https://staging-api.elasporelas.org.br/api/v1
```

---

## 3. Gerar Builds de Distribuição (Android e iOS)

Use o script `tool/build_release.sh`, que valida `flutter analyze` e `flutter test` antes de compilar:

```bash
chmod +x tool/build_release.sh

# APK de homologação (teste interno em aparelhos Android)
./tool/build_release.sh staging apk https://SEU-STAGING/api/v1

# App Bundle (.aab) de produção para Google Play Console
./tool/build_release.sh prod appbundle https://SUA-API-PROD/api/v1

# IPA de produção para TestFlight / App Store Connect (requer Xcode no macOS)
./tool/build_release.sh prod ipa https://SUA-API-PROD/api/v1
```

### Assinatura Android (Google Play)
1. Gere o keystore de produção (guarde fora do repositório!):
   ```bash
   keytool -genkey -v -keystore ~/elas-por-elas-release.jks \
     -keyalg RSA -keysize 2048 -validity 10000 -alias elas-release
   ```
2. Crie `android/key.properties` (ignorado pelo `.gitignore`) com `storePassword`, `keyPassword`, `keyAlias` e `storeFile`.

---

## 4. Checklist de Pré-Publicação (Segurança e Privacidade)
- [ ] Back-end respondendo exclusivamente em **HTTPS** com TLS válido.
- [ ] `FLAG_SECURE` ativo no Android e `PrivacyShieldWrapper` testado ao minimizar o app.
- [ ] Saída Rápida testada em todas as telas principais (abre Calculadora e limpa sessão).
- [ ] Atalhos `190`, `180` e `188` testados sem conexão à internet.
- [ ] Política de privacidade informando que o app **não coleta relatos**, **não exige conta para buscar ajuda** e **não armazena coordenadas GPS no servidor**.
