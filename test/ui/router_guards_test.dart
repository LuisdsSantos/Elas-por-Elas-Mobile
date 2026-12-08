import 'package:elas_por_elas_mobile/domain/models/user_role.dart';
import 'package:elas_por_elas_mobile/ui/core/router/app_router.dart';
import 'package:elas_por_elas_mobile/ui/core/router/app_routes.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppRouter — guards de acesso por perfil e camuflagem', () {
    test('força /camuflagem quando Saída Rápida está ativa', () {
      final String? redirect = AppRouter.evaluateRedirect(
        location: AppRoutes.mapa,
        isCamouflaged: true,
        isAuthenticated: false,
        role: null,
      );
      expect(redirect, AppRoutes.camuflagem);
    });

    test('permite acesso anônimo às telas públicas (Início, Mapa, Triagem, Voluntárias)', () {
      for (final String route in <String>[
        AppRoutes.inicio,
        AppRoutes.mapa,
        AppRoutes.triagem,
        AppRoutes.voluntarias,
      ]) {
        final String? redirect = AppRouter.evaluateRedirect(
          location: route,
          isCamouflaged: false,
          isAuthenticated: false,
          role: null,
        );
        expect(redirect, isNull, reason: 'Rota $route deve ser pública');
      }
    });

    test('bloqueia /painel-admin para visitante, USER e VOLUNTARIA', () {
      expect(
        AppRouter.evaluateRedirect(
          location: AppRoutes.painelAdmin,
          isCamouflaged: false,
          isAuthenticated: false,
          role: null,
        ),
        '${AppRoutes.login}?redirectTo=%2Fpainel-admin',
      );

      expect(
        AppRouter.evaluateRedirect(
          location: AppRoutes.painelAdmin,
          isCamouflaged: false,
          isAuthenticated: true,
          role: UserRole.voluntaria,
        ),
        AppRoutes.inicio,
      );

      expect(
        AppRouter.evaluateRedirect(
          location: AppRoutes.painelAdmin,
          isCamouflaged: false,
          isAuthenticated: true,
          role: UserRole.admin,
        ),
        isNull,
      );
    });

    test('redireciona /painel-voluntaria conforme role logada (paridade com api.js)', () {
      expect(
        AppRouter.evaluateRedirect(
          location: AppRoutes.painelVoluntaria,
          isCamouflaged: false,
          isAuthenticated: true,
          role: UserRole.admin,
        ),
        AppRoutes.painelAdmin,
      );

      expect(
        AppRouter.evaluateRedirect(
          location: AppRoutes.painelVoluntaria,
          isCamouflaged: false,
          isAuthenticated: true,
          role: UserRole.user,
        ),
        AppRoutes.meuApoio,
      );

      expect(
        AppRouter.evaluateRedirect(
          location: AppRoutes.painelVoluntaria,
          isCamouflaged: false,
          isAuthenticated: true,
          role: UserRole.voluntaria,
        ),
        isNull,
      );
    });

    test('resolvePostLoginDestination respeita redirectTo interno e papel do usuário', () {
      expect(
        AppRouter.resolvePostLoginDestination(
          role: UserRole.admin,
          redirectTo: null,
        ),
        AppRoutes.painelAdmin,
      );

      expect(
        AppRouter.resolvePostLoginDestination(
          role: UserRole.user,
          redirectTo: AppRoutes.mapa,
        ),
        AppRoutes.mapa,
      );

      expect(
        AppRouter.resolvePostLoginDestination(
          role: UserRole.user,
          redirectTo: 'https://externo.invalid',
        ),
        AppRoutes.meuApoio,
      );
    });
  });
}
