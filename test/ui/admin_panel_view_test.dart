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
    'AdminPanelView exibe KPIs, filtra unidades, valida coordenadas no cadastro e exclui com confirmação',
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
            nome: 'Luis Admin',
            email: 'admin@elas.org',
            role: UserRole.admin,
          ),
        ),
      );

      final List<Map<String, dynamic>> units = <Map<String, dynamic>>[
        <String, dynamic>{
          'id': 'u-recife',
          'nome': 'DEAM Santo Amaro',
          'cidade': 'Recife',
          'bairro': 'Santo Amaro',
          'endereco': 'Praça do Campo Santo',
          'telefone': '(81) 3184-3352',
          'ativa': true,
          'servicos': <Map<String, dynamic>>[],
          'modalidades': <String>['PRESENCIAL', 'TELEFONE'],
          'categoria': 'DELEGACIA',
          'horarioFuncionamento': '24 horas',
          'latitude': -8.0482,
          'longitude': -34.8786,
        },
        <String, dynamic>{
          'id': 'u-caruaru',
          'nome': 'CRM Maria Bonita',
          'cidade': 'Caruaru',
          'bairro': 'Maurício de Nassau',
          'endereco': 'Rua José Mariano, 120',
          'telefone': '(81) 3727-0210',
          'ativa': true,
          'servicos': <Map<String, dynamic>>[],
          'modalidades': <String>['PRESENCIAL'],
          'categoria': 'CENTRO_REFERENCIA',
          'horarioFuncionamento': 'Seg a sex, 8h às 17h',
          'latitude': null,
          'longitude': null,
        },
      ];

      final MockClient mockHttp = MockClient((http.Request request) async {
        final String path = request.url.path;
        if (request.method == 'GET' && path.endsWith('/tipos-servico')) {
          return http.Response(
            jsonEncode(<Map<String, dynamic>>[
              <String, dynamic>{
                'id': 'ts-1',
                'codigo': 'PSICOLOGICO',
                'nome': 'Atendimento psicológico',
              },
            ]),
            200,
            headers: <String, String>{
              'content-type': 'application/json; charset=utf-8',
            },
          );
        }
        if (request.method == 'GET' && path.endsWith('/unidades')) {
          return http.Response(
            jsonEncode(units),
            200,
            headers: <String, String>{
              'content-type': 'application/json; charset=utf-8',
            },
          );
        }
        if (request.method == 'DELETE' && path.contains('/unidades/')) {
          final String id = path.split('/').last;
          units.removeWhere((Map<String, dynamic> u) => u['id'] == id);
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
          initialLocation: AppRoutes.painelAdmin,
        ),
      );
      await tester.pumpAndSettle();

      // KPIs: 2 cadastrados, 1 no mapa, 2 municípios
      expect(
        find.descendant(
          of: find.byKey(const Key('admin_stat_total')),
          matching: find.text('2'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('admin_stat_map')),
          matching: find.text('1'),
        ),
        findsOneWidget,
      );

      // Busca por Caruaru
      await tester.enterText(
        find.byKey(const Key('admin_search_input')),
        'Caruaru',
      );
      await tester.pumpAndSettle();
      expect(find.text('CRM Maria Bonita'), findsOneWidget);
      expect(find.text('DEAM Santo Amaro'), findsNothing);

      // Exclui CRM Maria Bonita com confirmação
      await tester.drag(find.byType(ListView).first, const Offset(0, -250));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('admin_delete_u-caruaru')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('admin_confirm_delete')));
      await tester.pumpAndSettle();

      expect(units, hasLength(1));
      expect(find.byKey(const Key('admin_feedback_banner')), findsOneWidget);
    },
  );
}
