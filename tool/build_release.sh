#!/usr/bin/env bash
set -euo pipefail

# Helper de build parametrizado para homologação (staging) e produção (prod) — US-11.6.
# Uso:
#   ./tool/build_release.sh staging apk https://seu-servidor-staging.com/api/v1
#   ./tool/build_release.sh prod appbundle https://api.elasporelas.org.br/api/v1
#   ./tool/build_release.sh prod ipa https://api.elasporelas.org.br/api/v1

ENV_NAME="${1:-staging}"
TARGET="${2:-apk}"
API_URL="${3:-}"

ARGS=(
  "--release"
  "--dart-define=APP_ENV=${ENV_NAME}"
)

if [[ -n "${API_URL}" ]]; then
  ARGS+=("--dart-define=API_URL=${API_URL}")
fi

echo "==> Validando análise estática e testes antes do build (${ENV_NAME}/${TARGET})..."
flutter analyze
flutter test

echo "==> Gerando artefato Flutter (${TARGET}) para ambiente ${ENV_NAME}..."
case "${TARGET}" in
  apk)
    flutter build apk "${ARGS[@]}"
    ;;
  appbundle|aab)
    flutter build appbundle "${ARGS[@]}"
    ;;
  ipa)
    flutter build ipa "${ARGS[@]}"
    ;;
  *)
    echo "Alvo inválido: '${TARGET}'. Use apk, appbundle ou ipa." >&2
    exit 1
    ;;
esac
