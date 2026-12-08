import 'package:elas_por_elas_mobile/app.dart';
import 'package:elas_por_elas_mobile/data/repositories/session_repository.dart';
import 'package:elas_por_elas_mobile/data/services/local_cache_service.dart';
import 'package:elas_por_elas_mobile/data/services/session_storage.dart';
import 'package:elas_por_elas_mobile/domain/models/user_role.dart';
import 'package:elas_por_elas_mobile/domain/models/user_session.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets(
    'Saída Rápida limpa sessão, exibe calculadora funcional e permite retorno discreto',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final LocalCacheService cacheService = LocalCacheService(prefs);

      final InMemorySessionStorage storage = InMemorySessionStorage();
      final SessionRepository sessionRepository =
          SessionRepository(storage: storage);

      await sessionRepository.saveSession(
        UserSession(
          token: 'token-secreto',
          expiresAt: DateTime.now().add(const Duration(hours: 1)),
          user: const UserAccount(
            id: 'u-1',
            nome: 'Maria',
            email: 'maria@example.com',
            role: UserRole.user,
          ),
        ),
      );
      expect(sessionRepository.isAuthenticated, isTrue);

      await tester.pumpWidget(
        ElasPorElasApp(
          sessionRepository: sessionRepository,
          cacheService: cacheService,
        ),
      );
      await tester.pumpAndSettle();

      // Verifica renderização inicial com Saída Rápida e canais 190/180/188
      expect(find.byKey(const Key('quick_exit_button')), findsOneWidget);
      await tester.scrollUntilVisible(
        find.byKey(const Key('emergency_call_190')),
        200,
      );
      expect(find.byKey(const Key('emergency_call_190')), findsOneWidget);
      expect(find.byKey(const Key('emergency_call_180')), findsOneWidget);

      // Aciona Saída Rápida
      await tester.tap(find.byKey(const Key('quick_exit_button')));
      await tester.pumpAndSettle();

      // Sessão foi limpa e tela foi trocada pela Calculadora Camuflada
      expect(sessionRepository.isAuthenticated, isFalse);
      expect(find.byKey(const Key('camouflage_display')), findsOneWidget);
      expect(find.text('Elas por Elas'), findsNothing);

      // Testa operação básica na calculadora (7 + 8 = 15)
      await tester.tap(find.text('7'));
      await tester.pump();
      await tester.tap(find.text('+'));
      await tester.pump();
      await tester.tap(find.text('8'));
      await tester.pump();
      await tester.tap(find.text('='));
      await tester.pump();
      expect(find.text('15'), findsOneWidget);

      // Gesto discreto: manter pressionado o botão C retorna ao app (sem sessão)
      await tester.longPress(find.text('C'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('quick_exit_button')), findsOneWidget);
      expect(sessionRepository.isAuthenticated, isFalse);
    },
  );
}
