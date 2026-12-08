/// Exceção padronizada para falhas de comunicação com a API REST `elas-por-elas`.
class ApiException implements Exception {
  const ApiException({
    required this.statusCode,
    required this.message,
    this.details,
  });

  /// Código HTTP retornado pelo servidor (`0` indica falha de rede ou timeout).
  final int statusCode;

  /// Mensagem amigável em português exibível à usuária.
  final String message;

  /// Detalhes adicionais de validação retornados pelo `ApiExceptionHandler`.
  final String? details;

  bool get isNetworkError => statusCode == 0;
  bool get isUnauthorized => statusCode == 401;
  bool get isForbidden => statusCode == 403;
  bool get isNotFound => statusCode == 404;

  String get displayMessage =>
      (details != null && details!.trim().isNotEmpty) ? details! : message;

  @override
  String toString() => 'ApiException($statusCode): $displayMessage';
}
