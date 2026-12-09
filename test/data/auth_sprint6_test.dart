import 'dart:convert';

import 'package:elas_por_elas_mobile/data/repositories/auth_repository.dart';
import 'package:elas_por_elas_mobile/data/repositories/session_repository.dart';
import 'package:elas_por_elas_mobile/data/services/api_client.dart';
import 'package:elas_por_elas_mobile/data/services/session_storage.dart';
import 'package:elas_por_elas_mobile/domain/models/user_role.dart';
import 'package:elas_por_elas_mobile/domain/models/user_session.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('ApiClient renova token proativamente quando sessão está perto de expirar', () async {
    final SessionRepository sessionRepo =
        SessionRepository(storage: InMemorySessionStorage());
    await sessionRepo.saveSession(
      UserSession(
        token: 'jwt-antigo',
        expiresAt: DateTime.now().add(const Duration(minutes: 4)),
        user: const UserAccount(
          id: 'u-1',
          nome: 'Ana Silva',
          email: 'ana@elas.org',
          role: UserRole.user,
        ),
      ),
    );

    bool refreshCalled = false;
    String? tokenSentToMe;

    final MockClient mockHttp = MockClient((http.Request request) async {
      if (request.method == 'POST' && request.url.path.endsWith('/auth/refresh')) {
        refreshCalled = true;
        return http.Response(
          jsonEncode(<String, dynamic>{
            'token': 'jwt-renovado',
            'tipo': 'Bearer',
            'expiraEmMinutos': 60,
            'usuaria': <String, dynamic>{
              'id': 'u-1',
              'nome': 'Ana Silva',
              'email': 'ana@elas.org',
              'role': 'USER',
            },
          }),
          200,
          headers: <String, String>{
            'content-type': 'application/json; charset=utf-8',
          },
        );
      }
      if (request.method == 'GET' && request.url.path.endsWith('/auth/me')) {
        tokenSentToMe = request.headers['authorization'];
        return http.Response(
          jsonEncode(<String, dynamic>{
            'id': 'u-1',
            'nome': 'Ana Silva',
            'email': 'ana@elas.org',
            'role': 'USER',
          }),
          200,
          headers: <String, String>{
            'content-type': 'application/json; charset=utf-8',
          },
        );
      }
      return http.Response('{}', 404);
    });

    final ApiClient apiClient = ApiClient(
      baseUrl: 'https://api.test/api/v1',
      tokenProvider: () => sessionRepo.token,
      shouldRefreshToken: () => sessionRepo.session?.isNearExpiry() ?? false,
      httpClient: mockHttp,
    );
    final AuthRepository authRepo = AuthRepository(
      apiClient: apiClient,
      sessionRepository: sessionRepo,
    );
    apiClient.onRefreshToken = () async {
      final UserSession? s = await authRepo.refreshSession();
      return s != null;
    };

    await authRepo.fetchMe();

    expect(refreshCalled, isTrue);
    expect(sessionRepo.token, 'jwt-renovado');
    expect(tokenSentToMe, 'Bearer jwt-renovado');
  });

  test('AuthRepository altera senha e solicita recuperação', () async {
    final SessionRepository sessionRepo =
        SessionRepository(storage: InMemorySessionStorage());
    await sessionRepo.saveSession(
      UserSession(
        token: 'jwt-ok',
        expiresAt: DateTime.now().add(const Duration(hours: 1)),
        user: const UserAccount(
          id: 'u-1',
          nome: 'Ana Silva',
          email: 'ana@elas.org',
          role: UserRole.user,
        ),
      ),
    );

    final MockClient mockHttp = MockClient((http.Request request) async {
      if (request.method == 'POST' &&
          request.url.path.endsWith('/auth/alterar-senha')) {
        return http.Response(
          jsonEncode(<String, dynamic>{
            'mensagem': 'Senha atualizada com sucesso.',
          }),
          200,
          headers: <String, String>{
            'content-type': 'application/json; charset=utf-8',
          },
        );
      }
      if (request.method == 'POST' &&
          request.url.path.endsWith('/auth/recuperar-senha')) {
        return http.Response(
          jsonEncode(<String, dynamic>{
            'mensagem':
                'Se existir uma conta com este e-mail, enviaremos as instruções.',
          }),
          200,
          headers: <String, String>{
            'content-type': 'application/json; charset=utf-8',
          },
        );
      }
      return http.Response('{}', 404);
    });

    final ApiClient apiClient = ApiClient(
      baseUrl: 'https://api.test/api/v1',
      tokenProvider: () => sessionRepo.token,
      httpClient: mockHttp,
    );
    final AuthRepository authRepo = AuthRepository(
      apiClient: apiClient,
      sessionRepository: sessionRepo,
    );

    final String changedMsg = await authRepo.changePassword(
      senhaAtual: 'SenhaAntiga1',
      novaSenha: 'SenhaNova2026',
    );
    expect(changedMsg, contains('Senha atualizada'));

    final String recoveryMsg =
        await authRepo.requestPasswordRecovery(email: 'ana@elas.org');
    expect(recoveryMsg, contains('instruções'));
  });
}
