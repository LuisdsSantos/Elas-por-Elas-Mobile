import 'package:elas_por_elas_mobile/app.dart';
import 'package:elas_por_elas_mobile/data/repositories/session_repository.dart';
import 'package:elas_por_elas_mobile/data/services/local_cache_service.dart';
import 'package:elas_por_elas_mobile/data/services/session_storage.dart';
import 'package:elas_por_elas_mobile/ui/core/router/app_routes.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('Onboarding permite entrar sem cadastro e salva preferência',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final LocalCacheService cacheService = LocalCacheService(prefs);
    final SessionRepository sessionRepository =
        SessionRepository(storage: InMemorySessionStorage());

    await tester.pumpWidget(
      ElasPorElasApp(
        sessionRepository: sessionRepository,
        cacheService: cacheService,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Você não está sozinha nessa'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.byKey(const Key('onboarding_seek_help_card')),
      200,
    );
    await tester.tap(find.byKey(const Key('onboarding_seek_help_card')));
    await tester.pumpAndSettle();

    expect(cacheService.onboardingCompleted, isTrue);
    expect(find.byKey(const Key('home_path_triage')), findsOneWidget);
    expect(find.byKey(const Key('home_path_map')), findsOneWidget);
  });

  testWidgets('AboutView exibe limites da plataforma e FAQ accordion exclusivo',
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
        initialLocation: AppRoutes.quemSomos,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('O que a plataforma não faz'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.byKey(const Key('faq_item_0')),
      200,
    );
    await tester.tap(find.byKey(const Key('faq_item_0')));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('sem cadastro e sem informar nome ou e-mail'),
      findsOneWidget,
    );

    // Abrir item 1 deve fechar item 0 (comportamento exclusivo)
    await tester.scrollUntilVisible(
      find.byKey(const Key('faq_item_1')),
      200,
    );
    await tester.tap(find.byKey(const Key('faq_item_1')));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('sem cadastro e sem informar nome ou e-mail'),
      findsNothing,
    );
    expect(
      find.textContaining('verificar suas credenciais'),
      findsOneWidget,
    );
  });
}
