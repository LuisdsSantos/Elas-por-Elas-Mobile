import 'dart:convert';

import 'package:elas_por_elas_mobile/app.dart';
import 'package:elas_por_elas_mobile/data/repositories/session_repository.dart';
import 'package:elas_por_elas_mobile/data/services/api_client.dart';
import 'package:elas_por_elas_mobile/data/services/local_cache_service.dart';
import 'package:elas_por_elas_mobile/data/services/session_storage.dart';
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

  ApiClient createFakeApiClient() {
    final MockClient mockHttp = MockClient((http.Request request) async {
      if (request.url.path.endsWith('/unidades')) {
        return http.Response(
          jsonEncode(<Map<String, dynamic>>[
            <String, dynamic>{
              'id': 'u-clarice',
              'nome': 'Centro de Referência Clarice Lispector',
              'descricao': 'Acolhimento psicológico e jurídico gratuito.',
              'cidade': 'Recife',
              'bairro': 'Boa Vista',
              'endereco': 'Rua Bernardo Guimarães, 470',
              'telefone': '(81) 3355-3008',
              'ativa': true,
              'servicos': <Map<String, dynamic>>[
                <String, dynamic>{
                  'id': 's-1',
                  'codigo': 'PSICOLOGICO',
                  'nome': 'Atendimento psicológico',
                },
              ],
              'categoria': 'CENTRO_REFERENCIA',
              'horarioFuncionamento': 'Seg a sex, 8h às 17h',
              'modalidades': <String>['PRESENCIAL', 'WHATSAPP'],
              'latitude': -8.0597,
              'longitude': -34.8893,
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

  testWidgets('Triagem exibe alerta urgente 190 e filtra serviços por município',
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
        initialLocation: AppRoutes.triagem,
      ),
    );
    await tester.pumpAndSettle();

    // Pergunta 1: Sim -> Emergência 190
    expect(find.byKey(const Key('triage_step_label')), findsOneWidget);
    await tester.tap(find.byKey(const Key('triage_answer_yes')));
    await tester.pumpAndSettle();

    expect(find.text('Sua segurança vem primeiro'), findsOneWidget);
    expect(find.byKey(const Key('triage_urgent_190')), findsOneWidget);

    // Volta e navega até Apoio Psicológico (Não: perigo, violencia, direitos; Sim: emocional)
    await tester.tap(find.text('Voltar'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('triage_answer_no')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('triage_answer_no')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('triage_answer_no')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('triage_answer_yes')));
    await tester.pumpAndSettle();

    expect(find.text('Apoio psicológico'), findsOneWidget);

    // Seleciona Recife e busca serviços
    final Finder mainScroll = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.byKey(const Key('triage_municipio_dropdown')),
      200,
      scrollable: mainScroll,
    );
    await tester.tap(find.byKey(const Key('triage_municipio_dropdown')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Recife').last);
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.byKey(const Key('triage_search_button')),
      200,
      scrollable: mainScroll,
    );
    await tester.tap(find.byKey(const Key('triage_search_button')));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Centro de Referência Clarice Lispector'),
      250,
      scrollable: mainScroll,
    );
    expect(
      find.text('Centro de Referência Clarice Lispector'),
      findsOneWidget,
    );
  });
}
