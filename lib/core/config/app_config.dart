import 'package:flutter/foundation.dart';

/// Configurações de ambiente da aplicação lidas via `--dart-define`.
class AppConfig {
  const AppConfig._();

  static const String _apiUrlFromEnv = String.fromEnvironment('API_URL');

  /// Ativa modo offline/simulado via `--dart-define=MOCK_MODE=true`.
  static const bool mockMode = bool.fromEnvironment('MOCK_MODE');

  /// URL base da API REST (`elas-por-elas`).
  ///
  /// No emulador Android aponta por padrão para `10.0.2.2:8080`;
  /// no simulador iOS / desktop aponta para `localhost:8080`.
  static String get apiBaseUrl {
    if (_apiUrlFromEnv.isNotEmpty) {
      return _apiUrlFromEnv.endsWith('/')
          ? _apiUrlFromEnv.substring(0, _apiUrlFromEnv.length - 1)
          : _apiUrlFromEnv;
    }
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8080/api/v1';
    }
    return 'http://localhost:8080/api/v1';
  }

  /// Timeout padrão para chamadas à API principal.
  static const Duration apiTimeout = Duration(seconds: 12);

  /// Timeout padrão para consultas de roteamento OSRM.
  static const Duration osrmTimeout = Duration(seconds: 8);
}
