import 'dart:convert';

import 'package:elas_por_elas_mobile/app.dart';
import 'package:elas_por_elas_mobile/data/repositories/session_repository.dart';
import 'package:elas_por_elas_mobile/data/services/api_client.dart';
import 'package:elas_por_elas_mobile/data/services/local_cache_service.dart';
import 'package:elas_por_elas_mobile/data/services/session_storage.dart';
import 'package:elas_por_elas_mobile/ui/core/router/app_routes.dart';
import 'package:elas_por_elas_mobile/ui/features/volunteers/widgets/volunteer_detail_sheet.dart';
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

  ApiClient createFakeApiClient() {
    final MockClient mockHttp = MockClient((http.Request request) async {
      if (request.url.path.endsWith('/profissionais')) {
        return http.Response(
          jsonEncode(<Map<String, dynamic>>[
            <String, dynamic>{
              'id': 'p-1',
              'tipoServicoId': 'ts-1',
              'tipoServico': 'Atendimento psicológico',
              'nome': 'Dra. Ana Psicóloga',
              'telefone': '(81) 99999-1111',
              'area': 'PSICOLOGIA',
              'profissao': 'Psicóloga',
              'registroProfissional': 'CRP 02/12345',
              'biografia': 'Escuta acolhedora e atendimento on-line gratuito.',
              'cidadeUf': 'Recife, PE',
              'bairro': 'Boa Viagem',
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
              'status': 'APROVADA',
              'ativa': true,
              'verificadoEm': '2026-12-08T18:00:00Z',
              'criadoEm': '2026-12-08T17:00:00Z',
              'unidades': <Map<String, dynamic>>[],
            },
            <String, dynamic>{
              'id': 'p-2',
              'tipoServicoId': 'ts-2',
              'tipoServico': 'Atendimento jurídico',
              'nome': 'Dra. Carla Advogada',
              'telefone': '(81) 99999-2222',
              'area': 'DIREITO',
              'profissao': 'Advogada',
              'registroProfissional': 'OAB/PE 54321',
              'biografia': 'Orientação sobre medidas protetivas e guarda.',
              'cidadeUf': 'Olinda, PE',
              'bairro': 'Casa Caiada',
              'endereco': 'Escritório no centro',
              'modalidades': <String>['PRESENCIAL', 'TELEFONE'],
              'disponibilidade': 'Ter e Qui à tarde',
              'servicos': <Map<String, dynamic>>[
                <String, dynamic>{
                  'id': 'ts-2',
                  'codigo': 'JURIDICO',
                  'nome': 'Atendimento jurídico',
                },
              ],
              'status': 'APROVADA',
              'ativa': true,
              'verificadoEm': '2026-12-08T18:00:00Z',
              'criadoEm': '2026-12-08T17:00:00Z',
              'unidades': <Map<String, dynamic>>[],
            },
          ]),
          200,
          headers: <String, String>{
            'content-type': 'application/json; charset=utf-8',
          },
        );
      }
      return http.Response(
        jsonEncode(<Map<String, dynamic>>[]),
        200,
        headers: <String, String>{
          'content-type': 'application/json; charset=utf-8',
        },
      );
    });

    return ApiClient(
      baseUrl: 'http://localhost:8080/api/v1',
      tokenProvider: () => null,
      httpClient: mockHttp,
    );
  }

  testWidgets(
    'VolunteersView lista, filtra por área e abre perfil completo com aviso à equipe',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'prefs.onboarding_done': true,
      });
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final LocalCacheService cacheService = LocalCacheService(prefs);
      final SessionRepository sessionRepository =
          SessionRepository(storage: InMemorySessionStorage());

      await tester.pumpWidget(
        ElasPorElasApp(
          sessionRepository: sessionRepository,
          cacheService: cacheService,
          apiClient: createFakeApiClient(),
          initialLocation: AppRoutes.voluntarias,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('2 profissionais'), findsOneWidget);
      expect(find.text('Dra. Ana Psicóloga'), findsOneWidget);

      // Filtra por Direito
      await tester.tap(find.byKey(const Key('volunteer_area_DIREITO')));
      await tester.pumpAndSettle();

      expect(find.text('1 profissional'), findsOneWidget);
      expect(find.text('Dra. Carla Advogada'), findsOneWidget);
      expect(find.text('Dra. Ana Psicóloga'), findsNothing);

      // Abre modal de perfil completo (garante que o botão esteja acima da NavigationBar)
      await tester.ensureVisible(find.text('Ver perfil'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ver perfil'));
      await tester.pumpAndSettle();

      final Finder sheetScroll = find.descendant(
        of: find.byType(VolunteerDetailSheet),
        matching: find.byType(Scrollable),
      );
      await tester.scrollUntilVisible(
        find.text('Antes do primeiro contato'),
        180,
        scrollable: sheetScroll,
      );
      expect(find.text('Antes do primeiro contato'), findsOneWidget);

      // Aciona "Avisar a equipe"
      await tester.scrollUntilVisible(
        find.byKey(const Key('volunteer_report_button')),
        180,
        scrollable: sheetScroll,
      );
      await tester.tap(find.byKey(const Key('volunteer_report_button')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('confirm_volunteer_report')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('volunteer_report_feedback')), findsOneWidget);
    },
  );
}
