import 'dart:convert';

import 'package:elas_por_elas_mobile/data/services/api_client.dart';
import 'package:elas_por_elas_mobile/data/services/api_exception.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('ApiClient', () {
    test('anexa Authorization Bearer quando há token disponível', () async {
      String? capturedAuthHeader;

      final MockClient mockHttp = MockClient((http.Request request) async {
        capturedAuthHeader = request.headers['authorization'];
        return http.Response(
          jsonEncode(<String, dynamic>{'status': 'UP'}),
          200,
          headers: <String, String>{'content-type': 'application/json'},
        );
      });

      final ApiClient client = ApiClient(
        baseUrl: 'http://localhost:8080/api/v1',
        tokenProvider: () => 'meu-jwt',
        httpClient: mockHttp,
      );

      final dynamic body = await client.get('/health');
      expect(capturedAuthHeader, 'Bearer meu-jwt');
      expect((body as Map<String, dynamic>)['status'], 'UP');
    });

    test('aciona onUnauthorized e lança ApiException 401 em rota autenticada', () async {
      bool unauthorizedCalled = false;

      final MockClient mockHttp = MockClient((http.Request request) async {
        return http.Response('', 401);
      });

      final ApiClient client = ApiClient(
        baseUrl: 'http://localhost:8080/api/v1',
        tokenProvider: () => 'token-expirado',
        onUnauthorized: () async {
          unauthorizedCalled = true;
        },
        httpClient: mockHttp,
      );

      await expectLater(
        () => client.get('/meu-apoio', authenticated: true),
        throwsA(
          isA<ApiException>()
              .having((ApiException e) => e.statusCode, 'statusCode', 401)
              .having((ApiException e) => e.isUnauthorized, 'isUnauthorized', isTrue),
        ),
      );
      expect(unauthorizedCalled, isTrue);
    });

    test('interpreta payload de validação do ApiExceptionHandler (400)', () async {
      final MockClient mockHttp = MockClient((http.Request request) async {
        return http.Response(
          jsonEncode(<String, dynamic>{
            'status': 400,
            'error': 'Validação falhou',
            'details': 'email: deve ser um endereço de e-mail válido',
          }),
          400,
          headers: <String, String>{'content-type': 'application/json; charset=utf-8'},
        );
      });

      final ApiClient client = ApiClient(
        baseUrl: 'http://localhost:8080/api/v1',
        tokenProvider: () => null,
        httpClient: mockHttp,
      );

      await expectLater(
        () => client.post('/auth/login', body: <String, dynamic>{'email': 'x'}),
        throwsA(
          isA<ApiException>().having(
            (ApiException e) => e.displayMessage,
            'displayMessage',
            contains('email:'),
          ),
        ),
      );
    });

    test('retorna null para resposta 204 No Content', () async {
      final MockClient mockHttp = MockClient((http.Request request) async {
        return http.Response('', 204);
      });

      final ApiClient client = ApiClient(
        baseUrl: 'http://localhost:8080/api/v1',
        tokenProvider: () => 'jwt',
        httpClient: mockHttp,
      );

      final dynamic result = await client.delete('/meu-apoio/123', authenticated: true);
      expect(result, isNull);
    });
  });
}
