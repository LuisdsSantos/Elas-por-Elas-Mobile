import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../core/config/app_config.dart';
import 'api_exception.dart';

typedef TokenProvider = String? Function();
typedef UnauthorizedCallback = Future<void> Function();
typedef RefreshTokenCallback = Future<bool> Function();
typedef ShouldRefreshTokenCheck = bool Function();

/// Cliente HTTP centralizado para comunicação com a API REST `elas-por-elas`.
///
/// Responsável por:
/// - Anexar `Authorization: Bearer <token>` automaticamente quando houver sessão.
/// - Renovar proativamente o JWT via `onRefreshToken` quando próximo de expirar.
/// - Interpretar payloads de erro do `ApiExceptionHandler` do Spring Boot.
/// - Notificar expiração de sessão (`401`) em requisições autenticadas.
class ApiClient {
  ApiClient({
    required this.baseUrl,
    required this.tokenProvider,
    this.onUnauthorized,
    this.shouldRefreshToken,
    this.onRefreshToken,
    http.Client? httpClient,
    Duration? timeout,
  })  : _httpClient = httpClient ?? http.Client(),
        _timeout = timeout ?? AppConfig.apiTimeout;

  final String baseUrl;
  final TokenProvider tokenProvider;
  final UnauthorizedCallback? onUnauthorized;
  final ShouldRefreshTokenCheck? shouldRefreshToken;
  RefreshTokenCallback? onRefreshToken;
  final http.Client _httpClient;
  final Duration _timeout;
  Future<bool>? _refreshInFlight;

  Future<dynamic> get(
    String path, {
    Map<String, String>? queryParameters,
    bool authenticated = false,
  }) {
    return _request(
      method: 'GET',
      path: path,
      queryParameters: queryParameters,
      authenticated: authenticated,
    );
  }

  Future<dynamic> post(
    String path, {
    Object? body,
    bool authenticated = false,
  }) {
    return _request(
      method: 'POST',
      path: path,
      body: body,
      authenticated: authenticated,
    );
  }

  Future<dynamic> put(
    String path, {
    Object? body,
    bool authenticated = false,
  }) {
    return _request(
      method: 'PUT',
      path: path,
      body: body,
      authenticated: authenticated,
    );
  }

  Future<dynamic> patch(
    String path, {
    Object? body,
    bool authenticated = false,
  }) {
    return _request(
      method: 'PATCH',
      path: path,
      body: body,
      authenticated: authenticated,
    );
  }

  Future<dynamic> delete(
    String path, {
    bool authenticated = false,
  }) {
    return _request(
      method: 'DELETE',
      path: path,
      authenticated: authenticated,
    );
  }

  Future<dynamic> _request({
    required String method,
    required String path,
    Map<String, String>? queryParameters,
    Object? body,
    bool authenticated = false,
  }) async {
    final String normalizedPath = path.startsWith('/') ? path : '/$path';

    // Renovação proativa do JWT quando próximo de expirar (US-11.2)
    if (authenticated &&
        normalizedPath != '/auth/refresh' &&
        onRefreshToken != null &&
        (shouldRefreshToken?.call() ?? false)) {
      _refreshInFlight ??= onRefreshToken!().whenComplete(() {
        _refreshInFlight = null;
      });
      await _refreshInFlight;
    }

    final Uri uri = Uri.parse('$baseUrl$normalizedPath').replace(
      queryParameters: (queryParameters != null && queryParameters.isNotEmpty)
          ? queryParameters
          : null,
    );

    final Map<String, String> headers = <String, String>{
      HttpHeaders.acceptHeader: 'application/json',
    };
    if (body != null) {
      headers[HttpHeaders.contentTypeHeader] =
          'application/json; charset=UTF-8';
    }
    final String? token = tokenProvider();
    if (token != null && token.isNotEmpty) {
      headers[HttpHeaders.authorizationHeader] = 'Bearer $token';
    }

    final String? encodedBody = body != null ? jsonEncode(body) : null;

    http.Response response;
    try {
      final Future<http.Response> call = switch (method) {
        'GET' => _httpClient.get(uri, headers: headers),
        'POST' => _httpClient.post(uri, headers: headers, body: encodedBody),
        'PUT' => _httpClient.put(uri, headers: headers, body: encodedBody),
        'PATCH' => _httpClient.patch(uri, headers: headers, body: encodedBody),
        'DELETE' => _httpClient.delete(uri, headers: headers),
        _ => throw UnsupportedError('Método HTTP não suportado: $method'),
      };
      response = await call.timeout(_timeout);
    } on TimeoutException {
      throw const ApiException(
        statusCode: 0,
        message: 'O servidor demorou para responder. Tente novamente.',
      );
    } on SocketException {
      throw const ApiException(
        statusCode: 0,
        message:
            'Não foi possível conectar ao servidor. Verifique sua conexão.',
      );
    } on http.ClientException {
      throw const ApiException(
        statusCode: 0,
        message:
            'Não foi possível conectar ao servidor. Tente novamente em instantes.',
      );
    }

    if (response.statusCode == 401 && authenticated) {
      if (onUnauthorized != null) {
        await onUnauthorized!();
      }
      throw const ApiException(
        statusCode: 401,
        message: 'Sua sessão expirou. Entre novamente.',
      );
    }

    if (response.statusCode == 204 || response.bodyBytes.isEmpty) {
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return null;
      }
    }

    dynamic decoded;
    if (response.bodyBytes.isNotEmpty) {
      final String bodyText = utf8.decode(response.bodyBytes);
      try {
        decoded = jsonDecode(bodyText);
      } on FormatException {
        decoded = null;
      }
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      String? errorMessage;
      String? details;
      if (decoded is Map<String, dynamic>) {
        errorMessage = decoded['error'] as String?;
        details = decoded['details'] as String?;
      }
      throw ApiException(
        statusCode: response.statusCode,
        message: errorMessage ?? 'Não foi possível concluir a operação.',
        details: details,
      );
    }

    return decoded;
  }

  void dispose() {
    _httpClient.close();
  }
}
