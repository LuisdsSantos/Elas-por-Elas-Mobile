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

  testWidgets(
    'Fluxo completo de redefinição de senha rejeita token usado e retorna ao login com banner de sucesso',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'prefs.onboarding_done': true,
      });
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final LocalCacheService cacheService = LocalCacheService(prefs);
      final SessionRepository sessionRepository =
          SessionRepository(storage: InMemorySessionStorage());

      bool tokenUsed = false;

      final MockClient mockHttp = MockClient((http.Request request) async {
        if (request.method == 'POST' &&
            request.url.path.endsWith('/auth/redefinir-senha')) {
          final Map<String, dynamic> body =
              jsonDecode(request.body) as Map<String, dynamic>;
          final String token = body['token'] as String;
          if (token != 'valid-reset-token-1234567890' || tokenUsed) {
            return http.Response(
              jsonEncode(<String, dynamic>{
                'error': 'Link de redefinição inválido, expirado ou já utilizado.',
              }),
              400,
              headers: <String, String>{
                'content-type': 'application/json; charset=utf-8',
              },
            );
          }
          tokenUsed = true;
          return http.Response(
            jsonEncode(<String, dynamic>{
              'mensagem': 'Senha redefinida com sucesso.',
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
        tokenProvider: () => null,
        httpClient: mockHttp,
      );

      await tester.pumpWidget(
        ElasPorElasApp(
          sessionRepository: sessionRepository,
          cacheService: cacheService,
          apiClient: apiClient,
          initialLocation:
              '${AppRoutes.redefinirSenha}?token=expired-or-invalid-token-0000',
        ),
      );
      await tester.pumpAndSettle();

      // 1. Token inválido/expirado mostra erro claro
      await tester.enterText(
        find.byKey(const Key('reset_pw_new_input')),
        'NovaSenha2026',
      );
      await tester.enterText(
        find.byKey(const Key('reset_pw_confirm_input')),
        'NovaSenha2026',
      );
      await tester.scrollUntilVisible(
        find.byKey(const Key('reset_pw_submit_btn')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('reset_pw_submit_btn')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('reset_pw_error_banner')), findsOneWidget);

      // 2. Token válido redefine e retorna ao login com banner de sucesso
      await tester.enterText(
        find.byKey(const Key('reset_pw_token_input')),
        'valid-reset-token-1234567890',
      );
      await tester.tap(find.byKey(const Key('reset_pw_submit_btn')));
      await tester.pumpAndSettle();

      expect(tokenUsed, isTrue);
      expect(
        find.byKey(const Key('login_reset_success_banner')),
        findsOneWidget,
      );
      expect(find.text('Acesse sua conta!'), findsOneWidget);
    },
  );
}
