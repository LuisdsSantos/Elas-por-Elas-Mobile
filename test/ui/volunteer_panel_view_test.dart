import 'dart:convert';

import 'package:elas_por_elas_mobile/app.dart';
import 'package:elas_por_elas_mobile/data/repositories/session_repository.dart';
import 'package:elas_por_elas_mobile/data/services/api_client.dart';
import 'package:elas_por_elas_mobile/data/services/local_cache_service.dart';
import 'package:elas_por_elas_mobile/data/services/session_storage.dart';
import 'package:elas_por_elas_mobile/domain/models/user_role.dart';
import 'package:elas_por_elas_mobile/domain/models/user_session.dart';
import 'package:elas_por_elas_mobile/ui/core/router/app_routes.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets(
    'Painel da Voluntária exibe status, alterna disponibilidade, abre guia offline e desativa perfil',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'prefs.onboarding_done': true,
      });
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final LocalCacheService cacheService = LocalCacheService(prefs);
      final SessionRepository sessionRepository =
          SessionRepository(storage: InMemorySessionStorage());

      await sessionRepository.saveSession(
        UserSession(
          token: 'jwt-vol',
          expiresAt: DateTime.now().add(const Duration(hours: 1)),
          user: const UserAccount(
            id: 'vol-1',
            nome: 'Dra. Beatriz Costa',
            email: 'bia@elas.org',
            role: UserRole.voluntaria,
          ),
        ),
      );

      bool isActive = true;
      bool deleted = false;

      Map<String, dynamic> profilePayload() => <String, dynamic>{
            'id': 'prof-1',
            'tipoServicoId': 'ts-1',
            'tipoServico': 'Atendimento psicológico',
            'nome': 'Dra. Beatriz Costa',
            'telefone': '(81) 99999-8888',
            'area': 'PSICOLOGIA',
            'profissao': 'Psicóloga',
            'registroProfissional': 'CRP 02/99999',
            'biografia':
                'Escuta acolhedora, ética e sigilosa para mulheres em situação de vulnerabilidade em Pernambuco.',
            'cidadeUf': 'Recife, PE',
            'bairro': 'Boa Vista',
            'endereco': null,
            'modalidades': <String>['ONLINE', 'WHATSAPP'],
            'disponibilidade': 'Seg e Qua à noite',
            'servicos': <Map<String, dynamic>>[
              <String, dynamic>{
                'id': 'ts-1',
                'codigo': 'PSICOLOGICO',
                'nome': 'Atendimento psicológico',
              },
            ],
            'status': 'EM_ANALISE',
            'ativa': isActive,
            'verificadoEm': null,
            'criadoEm': '2026-12-08T19:00:00Z',
            'unidades': <Map<String, dynamic>>[],
          };

      final MockClient mockHttp = MockClient((http.Request request) async {
        final String path = request.url.path;
        if (request.method == 'GET' && path.endsWith('/profissionais/me')) {
          return http.Response(
            jsonEncode(profilePayload()),
            200,
            headers: <String, String>{
              'content-type': 'application/json; charset=utf-8',
            },
          );
        }
        if (request.method == 'PATCH' &&
            path.endsWith('/profissionais/me/disponibilidade')) {
          final Map<String, dynamic> body =
              jsonDecode(request.body) as Map<String, dynamic>;
          isActive = body['disponivel'] as bool;
          return http.Response(
            jsonEncode(profilePayload()),
            200,
            headers: <String, String>{
              'content-type': 'application/json; charset=utf-8',
            },
          );
        }
        if (request.method == 'DELETE' && path.endsWith('/profissionais/me')) {
          deleted = true;
          return http.Response('', 204);
        }
        return http.Response(jsonEncode(<dynamic>[]), 200);
      });

      final ApiClient apiClient = ApiClient(
        baseUrl: 'http://localhost:8080/api/v1',
        tokenProvider: () => sessionRepository.token,
        httpClient: mockHttp,
      );

      await tester.pumpWidget(
        ElasPorElasApp(
          sessionRepository: sessionRepository,
          cacheService: cacheService,
          apiClient: apiClient,
          initialLocation: AppRoutes.painelVoluntaria,
        ),
      );
      await tester.pumpAndSettle();

      // Verifica status EM_ANALISE e checklist 100%
      expect(find.byKey(const Key('vol_status_pending')), findsOneWidget);
      expect(find.text('Perfil completo!'), findsOneWidget);

      // Pausa disponibilidade via PATCH
      await tester.tap(find.byKey(const Key('vol_availability_switch')));
      await tester.pumpAndSettle();
      expect(isActive, isFalse);
      expect(find.text('Em pausa'), findsOneWidget);

      // Abre aba Materiais e consulta guia offline
      await tester.tap(find.text('Materiais'));
      await tester.pumpAndSettle();
      expect(find.text('Primeiro acolhimento'), findsOneWidget);

      // Abre aba Conta e desativa o perfil
      await tester.tap(find.text('Conta'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('vol_deactivate_btn')));
      await tester.tap(find.byKey(const Key('vol_deactivate_btn')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('vol_confirm_deactivate')));
      await tester.pumpAndSettle();

      expect(deleted, isTrue);
      expect(sessionRepository.isAuthenticated, isFalse);
    },
  );
}
