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
    'AdminPanelView lista e aprova voluntária pendente (US-11.1)',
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
          token: 'jwt-admin',
          expiresAt: DateTime.now().add(const Duration(hours: 1)),
          user: const UserAccount(
            id: 'admin-1',
            nome: 'Coordenação',
            email: 'admin@elas.org',
            role: UserRole.admin,
          ),
        ),
      );

      bool approved = false;

      final MockClient mockHttp = MockClient((http.Request request) async {
        final String path = request.url.path;
        if (request.method == 'GET' && path.endsWith('/tipos-servico')) {
          return http.Response(
            jsonEncode(<Map<String, dynamic>>[]),
            200,
            headers: <String, String>{
              'content-type': 'application/json; charset=utf-8',
            },
          );
        }
        if (request.method == 'GET' && path.endsWith('/unidades')) {
          return http.Response(
            jsonEncode(<Map<String, dynamic>>[]),
            200,
            headers: <String, String>{
              'content-type': 'application/json; charset=utf-8',
            },
          );
        }
        if (request.method == 'GET' &&
            path.endsWith('/profissionais/pendentes')) {
          return http.Response(
            jsonEncode(<Map<String, dynamic>>[
              if (!approved)
                <String, dynamic>{
                  'id': 'prof-pend-1',
                  'tipoServicoId': 'ts-1',
                  'tipoServico': 'Atendimento psicológico',
                  'nome': 'Dra. Camila Melo',
                  'telefone': '(81) 99999-2222',
                  'area': 'PSICOLOGIA',
                  'profissao': 'Psicóloga',
                  'registroProfissional': 'CRP 02/55443',
                  'biografia': 'Atendimento acolhedor para mulheres em Recife.',
                  'cidadeUf': 'Recife, PE',
                  'modalidades': <String>['ONLINE'],
                  'servicos': <Map<String, dynamic>>[],
                  'status': 'EM_ANALISE',
                  'ativa': true,
                  'verificadoEm': null,
                  'unidades': <Map<String, dynamic>>[],
                },
            ]),
            200,
            headers: <String, String>{
              'content-type': 'application/json; charset=utf-8',
            },
          );
        }
        if (request.method == 'POST' &&
            path.endsWith('/profissionais/prof-pend-1/verificacao')) {
          approved = true;
          return http.Response(
            jsonEncode(<String, dynamic>{
              'id': 'prof-pend-1',
              'tipoServicoId': 'ts-1',
              'tipoServico': 'Atendimento psicológico',
              'nome': 'Dra. Camila Melo',
              'area': 'PSICOLOGIA',
              'registroProfissional': 'CRP 02/55443',
              'modalidades': <String>['ONLINE'],
              'servicos': <Map<String, dynamic>>[],
              'status': 'APROVADA',
              'ativa': true,
              'verificadoEm': '2026-12-08T21:00:00Z',
              'unidades': <Map<String, dynamic>>[],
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
        tokenProvider: () => sessionRepository.token,
        httpClient: mockHttp,
      );

      await tester.pumpWidget(
        ElasPorElasApp(
          sessionRepository: sessionRepository,
          cacheService: cacheService,
          apiClient: apiClient,
          initialLocation: AppRoutes.painelAdmin,
        ),
      );
      await tester.pumpAndSettle();

      // Abre a aba "Voluntárias"
      await tester.tap(find.byKey(const Key('admin_tab_volunteers')));
      await tester.pumpAndSettle();

      expect(find.text('Dra. Camila Melo'), findsOneWidget);
      expect(find.textContaining('CRP 02/55443'), findsOneWidget);

      // Aprova registro
      await tester.tap(find.byKey(const Key('admin_approve_vol_prof-pend-1')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('admin_confirm_approve_vol')));
      await tester.pumpAndSettle();

      expect(approved, isTrue);
      expect(find.text('Nenhuma voluntária pendente.'), findsOneWidget);
    },
  );

  testWidgets(
    'VolunteerPanelView exibe aba Moderação, alterna turno e abre modal Alterar senha',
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
            id: 'vol-2',
            nome: 'Dra. Luiza Prado',
            email: 'luiza@elas.org',
            role: UserRole.voluntaria,
          ),
        ),
      );

      bool shiftMine = false;
      int shiftOccupied = 1;

      final MockClient mockHttp = MockClient((http.Request request) async {
        final String path = request.url.path;
        if (request.method == 'GET' && path.endsWith('/profissionais/me')) {
          return http.Response(
            jsonEncode(<String, dynamic>{
              'id': 'prof-2',
              'tipoServicoId': 'ts-1',
              'tipoServico': 'Atendimento jurídico',
              'nome': 'Dra. Luiza Prado',
              'telefone': '(81) 99999-3333',
              'area': 'DIREITO',
              'profissao': 'Advogada',
              'registroProfissional': 'OAB/PE 44321',
              'biografia':
                  'Orientação jurídica gratuita e sigilosa sobre medidas protetivas e direitos.',
              'cidadeUf': 'Recife, PE',
              'modalidades': <String>['ONLINE'],
              'disponibilidade': 'Terças à noite',
              'servicos': <Map<String, dynamic>>[],
              'status': 'APROVADA',
              'ativa': true,
              'verificadoEm': '2026-12-08T19:00:00Z',
              'unidades': <Map<String, dynamic>>[],
            }),
            200,
            headers: <String, String>{
              'content-type': 'application/json; charset=utf-8',
            },
          );
        }
        if (request.method == 'GET' && path.endsWith('/rodas/moderacao')) {
          return http.Response(
            jsonEncode(<String, dynamic>{
              'alertasRisco': <Map<String, dynamic>>[],
              'denuncias': <Map<String, dynamic>>[],
              'turnos': <Map<String, dynamic>>[
                <String, dynamic>{
                  'id': 'shift-seg',
                  'diaSemana': 'Segunda',
                  'horario': '19h às 21h',
                  'vagas': 2,
                  'ocupadas': shiftOccupied,
                  'minha': shiftMine,
                },
              ],
            }),
            200,
            headers: <String, String>{
              'content-type': 'application/json; charset=utf-8',
            },
          );
        }
        if (request.method == 'POST' &&
            path.endsWith('/rodas/moderacao/turnos/shift-seg/alternar')) {
          shiftMine = !shiftMine;
          shiftOccupied += shiftMine ? 1 : -1;
          return http.Response(
            jsonEncode(<String, dynamic>{
              'id': 'shift-seg',
              'diaSemana': 'Segunda',
              'horario': '19h às 21h',
              'vagas': 2,
              'ocupadas': shiftOccupied,
              'minha': shiftMine,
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

      // Abre aba Moderação e assume um turno
      await tester.tap(find.byKey(const Key('vol_tab_moderation')));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.byKey(const Key('vol_shift_btn_shift-seg')),
        250,
        scrollable: find.descendant(
          of: find.byType(ListView),
          matching: find.byType(Scrollable),
        ).first,
      );
      await tester.pumpAndSettle();
      expect(find.text('Escala semanal de turnos'), findsOneWidget);
      await tester.tap(find.byKey(const Key('vol_shift_btn_shift-seg')));
      await tester.pumpAndSettle();
      expect(find.text('Sair do turno'), findsOneWidget);

      // Abre aba Conta e abre modal Alterar senha
      await tester.tap(find.text('Conta'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('vol_change_password_btn')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('change_pw_current')), findsOneWidget);
      expect(find.byKey(const Key('change_pw_new')), findsOneWidget);
    },
  );
}
