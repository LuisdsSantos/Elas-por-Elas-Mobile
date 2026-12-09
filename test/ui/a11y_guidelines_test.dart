import 'package:elas_por_elas_mobile/app.dart';
import 'package:elas_por_elas_mobile/data/repositories/session_repository.dart';
import 'package:elas_por_elas_mobile/data/services/local_cache_service.dart';
import 'package:elas_por_elas_mobile/data/services/session_storage.dart';
import 'package:elas_por_elas_mobile/ui/core/router/app_routes.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('Diretrizes de Acessibilidade (WCAG AA / TalkBack / VoiceOver)', () {
    testWidgets('Tela Inicial e Login atendem tap targets e labels semânticos',
        (WidgetTester tester) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      try {
        SharedPreferences.setMockInitialValues(<String, Object>{
          'prefs.onboarding_done': true,
        });
        final SharedPreferences prefs = await SharedPreferences.getInstance();
        final LocalCacheService cache = LocalCacheService(prefs);
        final SessionRepository session =
            SessionRepository(storage: InMemorySessionStorage());

        await tester.pumpWidget(
          ElasPorElasApp(
            sessionRepository: session,
            cacheService: cache,
            initialLocation: AppRoutes.inicio,
          ),
        );
        await tester.pumpAndSettle();

        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

        // Valida também a tela de Login
        await tester.pumpWidget(
          ElasPorElasApp(
            sessionRepository: session,
            cacheService: cache,
            initialLocation: AppRoutes.login,
          ),
        );
        await tester.pumpAndSettle();

        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      } finally {
        handle.dispose();
      }
    });
  });
}
