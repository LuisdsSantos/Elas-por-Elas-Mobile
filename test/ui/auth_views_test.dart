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

  testWidgets('Login de usuária comum redireciona para Meu Apoio e exibe favoritos',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'prefs.onboarding_done': true,
    });
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final LocalCacheService cacheService = LocalCacheService(prefs);
    final SessionRepository sessionRepository =
        SessionRepository(storage: InMemorySessionStorage());

    final MockClient mockHttp = MockClient((http.Request request) async {
      final String path = request.url.path;
      if (request.method == 'POST' && path.endsWith('/auth/login')) {
        return http.Response(
          jsonEncode(<String, dynamic>{
            'token': 'jwt-token',
            'tipo': 'Bearer',
            'expiraEmMinutos': 60,
            'usuaria': <String, dynamic>{
              'id': 'u-1',
              'nome': 'Joana Lima',
              'email': 'joana@elas.org',
              'cidadeUf': 'Recife, PE',
              'role': 'USER',
            },
          }),
          200,
          headers: <String, String>{
            'content-type': 'application/json; charset=utf-8',
          },
        );
      }
      if (request.method == 'GET' && path.endsWith('/meu-apoio')) {
        return http.Response(
          jsonEncode(<Map<String, dynamic>>[
            <String, dynamic>{
              'id': 'fav-1',
              'unidadeId': 'unit-1',
              'unidadeNome': 'Centro de Referência Clarice Lispector',
              'profissionalId': null,
              'profissionalNome': null,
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
        initialLocation: AppRoutes.login,
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('login_email_input')),
      'joana@elas.org',
    );
    await tester.enterText(
      find.byKey(const Key('login_password_input')),
      'Senha123',
    );

    await tester.ensureVisible(find.byKey(const Key('login_submit_button')));
    await tester.tap(find.byKey(const Key('login_submit_button')));
    await tester.pumpAndSettle();

    expect(find.text('Olá, Joana'), findsOneWidget);
    expect(find.text('1 item salvo'), findsOneWidget);
    expect(
      find.text('Centro de Referência Clarice Lispector'),
      findsOneWidget,
    );
  });
}
