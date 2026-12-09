import 'package:flutter/foundation.dart';

/// Ambientes de execução suportados via `--dart-define=APP_ENV=...`.
enum AppEnvironment {
  dev('dev'),
  staging('staging'),
  prod('prod');

  const AppEnvironment(this.nameValue);
  final String nameValue;

  static AppEnvironment fromString(String raw) {
    return switch (raw.trim().toLowerCase()) {
      'staging' || 'homolog' || 'hml' => AppEnvironment.staging,
      'prod' || 'production' => AppEnvironment.prod,
      _ => AppEnvironment.dev,
    };
  }
}

/// Configurações de ambiente da aplicação lidas via `--dart-define`.
class AppConfig {
  const AppConfig._();

  static const String _envRaw =
      String.fromEnvironment('APP_ENV', defaultValue: 'dev');
  static const String _apiUrlFromEnv = String.fromEnvironment('API_URL');

  /// Ambiente atual (`dev`, `staging` ou `prod`).
  static AppEnvironment get environment => AppEnvironment.fromString(_envRaw);

  /// Ativa modo offline/simulado via `--dart-define=MOCK_MODE=true`.
  static const bool mockMode = bool.fromEnvironment('MOCK_MODE');

  /// URL base da API REST (`elas-por-elas`).
  ///
  /// Prioridade:
  /// 1. `--dart-define=API_URL=https://...` (sempre vence).
  /// 2. Presets de ambiente (`staging` / `prod`).
  /// 3. Desenvolvimento local (`10.0.2.2:8080` no Android Emulator; `localhost:8080` no iOS/desktop).
  static String get apiBaseUrl {
    if (_apiUrlFromEnv.isNotEmpty) {
      return _trimTrailingSlash(_apiUrlFromEnv);
    }
    switch (environment) {
      case AppEnvironment.staging:
        return 'https://staging-api.elasporelas.org.br/api/v1';
      case AppEnvironment.prod:
        return 'https://api.elasporelas.org.br/api/v1';
      case AppEnvironment.dev:
        if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
          return 'http://10.0.2.2:8080/api/v1';
        }
        return 'http://localhost:8080/api/v1';
    }
  }

  /// Timeout padrão para chamadas à API principal.
  static const Duration apiTimeout = Duration(seconds: 12);

  /// Timeout padrão para consultas de roteamento OSRM.
  static const Duration osrmTimeout = Duration(seconds: 8);

  static String _trimTrailingSlash(String value) {
    return value.endsWith('/') ? value.substring(0, value.length - 1) : value;
  }
}
