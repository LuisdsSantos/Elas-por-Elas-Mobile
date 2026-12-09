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
    'Roda de Conversa valida apelido anônimo, bloqueia PII e exibe alerta 190 em risco',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'prefs.onboarding_done': true,
      });
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final LocalCacheService cacheService = LocalCacheService(prefs);
      final SessionRepository sessionRepository =
          SessionRepository(storage: InMemorySessionStorage());

      // Simula API offline para validar fallback local da Roda de Conversa
      final MockClient mockHttp = MockClient((http.Request request) async {
        return http.Response('{"error":"indisponivel"}', 503);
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
          initialLocation: AppRoutes.rodaDeConversa,
        ),
      );
      await tester.pumpAndSettle();

      // 1. Escolhe sugestão de apelido "Brisa"
      await tester.tap(find.byKey(const Key('community_suggest_Brisa')));
      await tester.pumpAndSettle();

      // 2. Tenta entrar sem aceitar combinados -> exibe erro
      await tester.scrollUntilVisible(
        find.byKey(const Key('community_join_btn')),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('community_join_btn')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('community_join_error')), findsOneWidget);

      // 3. Aceita combinados e entra na roda
      await tester.ensureVisible(
        find.byKey(const Key('community_rules_checkbox')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('community_rules_checkbox')));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.byKey(const Key('community_join_btn')),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('community_join_btn')));
      await tester.pumpAndSettle();

      expect(find.textContaining('Você: Brisa'), findsOneWidget);

      // 4. Envia texto com telefone -> bloqueado pelo filtro anti-PII
      await tester.enterText(
        find.byKey(const Key('community_message_input')),
        'Meu número é (81) 98888-7777',
      );
      await tester.tap(find.byKey(const Key('community_send_btn')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('community_alert_banner')), findsOneWidget);
      expect(find.textContaining('não envie telefone'), findsOneWidget);

      // 5. Envia mensagem com sinal de perigo imediato -> exibe alerta 190 e resposta da Moderação
      await tester.enterText(
        find.byKey(const Key('community_message_input')),
        'Socorro, estou em perigo agora',
      );
      await tester.tap(find.byKey(const Key('community_send_btn')));
      await tester.pumpAndSettle();
      expect(find.text('Ligar 190 agora'), findsOneWidget);
      expect(find.textContaining('Sua segurança vem primeiro'), findsOneWidget);
    },
  );
}
