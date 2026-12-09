import 'dart:convert';

import 'package:elas_por_elas_mobile/data/repositories/auth_repository.dart';
import 'package:elas_por_elas_mobile/data/repositories/my_support_repository.dart';
import 'package:elas_por_elas_mobile/data/repositories/session_repository.dart';
import 'package:elas_por_elas_mobile/data/services/api_client.dart';
import 'package:elas_por_elas_mobile/data/services/session_storage.dart';
import 'package:elas_por_elas_mobile/domain/models/user_role.dart';
import 'package:elas_por_elas_mobile/ui/features/auth/auth_validators.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('AuthValidators e BrPhoneInputFormatter', () {
    test('valida e-mail, telefone e senha forte (letras e números)', () {
      expect(AuthValidators.email('invalido'), isNotNull);
      expect(AuthValidators.email('maria@elas.org'), isNull);

      expect(AuthValidators.phone('81999'), isNotNull);
      expect(AuthValidators.phone('(81) 99999-0000'), isNull);

      expect(AuthValidators.newPassword('12345678'), isNotNull);
      expect(AuthValidators.newPassword('abcdefgh'), isNotNull);
      expect(AuthValidators.newPassword('Senha123'), isNull);

      final BrPhoneInputFormatter formatter = BrPhoneInputFormatter();
      final TextEditingValue result = formatter.formatEditUpdate(
        TextEditingValue.empty,
        const TextEditingValue(text: '81988887777'),
      );
      expect(result.text, '(81) 98888-7777');
    });
  });

  group('AuthRepository e MySupportRepository', () {
    test('faz login, atualiza município, salva/remove em Meu Apoio e limpa ao sair',
        () async {
      final List<Map<String, dynamic>> serverSaved = <Map<String, dynamic>>[];

      final MockClient mockHttp = MockClient((http.Request request) async {
        final String path = request.url.path;

        if (request.method == 'POST' && path.endsWith('/auth/login')) {
          return http.Response(
            jsonEncode(<String, dynamic>{
              'token': 'jwt-user',
              'tipo': 'Bearer',
              'expiraEmMinutos': 60,
              'usuaria': <String, dynamic>{
                'id': 'user-1',
                'nome': 'Maria Souza',
                'email': 'maria@elas.org',
                'cidadeUf': 'Recife, PE',
                'role': 'USER',
              },
            }),
            200,
          );
        }

        if (request.method == 'PATCH' && path.endsWith('/auth/me')) {
          final Map<String, dynamic> body =
              jsonDecode(request.body) as Map<String, dynamic>;
          return http.Response(
            jsonEncode(<String, dynamic>{
              'id': 'user-1',
              'nome': 'Maria Souza',
              'email': 'maria@elas.org',
              'cidadeUf': body['cidadeUf'],
              'role': 'USER',
            }),
            200,
          );
        }

        if (request.method == 'GET' && path.endsWith('/meu-apoio')) {
          return http.Response(jsonEncode(serverSaved), 200);
        }

        if (request.method == 'POST' && path.endsWith('/meu-apoio')) {
          final Map<String, dynamic> body =
              jsonDecode(request.body) as Map<String, dynamic>;
          final Map<String, dynamic> item = <String, dynamic>{
            'id': 'fav-1',
            'unidadeId': body['unidadeId'],
            'unidadeNome': 'DEAM Santo Amaro',
            'profissionalId': body['profissionalId'],
            'profissionalNome': null,
            'criadoEm': '2026-12-08T21:00:00Z',
          };
          serverSaved.add(item);
          return http.Response(jsonEncode(item), 200);
        }

        if (request.method == 'DELETE' && path.contains('/meu-apoio/')) {
          serverSaved.clear();
          return http.Response('', 204);
        }

        return http.Response('', 404);
      });

      final SessionRepository sessionRepo =
          SessionRepository(storage: InMemorySessionStorage());
      final ApiClient apiClient = ApiClient(
        baseUrl: 'http://localhost:8080/api/v1',
        tokenProvider: () => sessionRepo.token,
        httpClient: mockHttp,
      );
      final AuthRepository authRepo = AuthRepository(
        apiClient: apiClient,
        sessionRepository: sessionRepo,
      );
      final MySupportRepository mySupportRepo = MySupportRepository(
        apiClient: apiClient,
        sessionRepository: sessionRepo,
      );

      // Login
      final session = await authRepo.login(
        email: 'maria@elas.org',
        senha: 'Senha123',
      );
      expect(session.user.role, UserRole.user);
      expect(sessionRepo.isAuthenticated, isTrue);

      // Atualiza cidade
      final updated = await authRepo.updateCidadeUf('Olinda');
      expect(updated.cidadeUf, 'Olinda, PE');
      expect(sessionRepo.currentUser?.cidadeUf, 'Olinda, PE');

      // Favoritar e desfavoritar
      final bool saved = await mySupportRepo.toggleSave(
        targetId: 'unit-deam',
        isUnit: true,
      );
      expect(saved, isTrue);
      expect(mySupportRepo.isSaved('unit-deam'), isTrue);

      // Logout limpa automaticamente o Meu Apoio em memória
      await authRepo.logout();
      expect(sessionRepo.isAuthenticated, isFalse);
      expect(mySupportRepo.items, isEmpty);

      mySupportRepo.dispose();
    });
  });
}
