import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../data/repositories/session_repository.dart';
import '../../../domain/models/user_role.dart';
import '../../features/about/views/about_view.dart';
import '../../features/admin_panel/views/admin_panel_view.dart';
import '../../features/auth/views/login_view.dart';
import '../../features/auth/views/register_user_view.dart';
import '../../features/auth/views/register_volunteer_view.dart';
import '../../features/auth/views/reset_password_view.dart';
import '../../features/community/views/community_view.dart';
import '../../features/home/views/home_view.dart';
import '../../features/map/views/map_view.dart';
import '../../features/my_support/views/my_support_view.dart';
import '../../features/onboarding/views/onboarding_view.dart';
import '../../features/triage/views/triage_view.dart';
import '../../features/volunteer_panel/views/volunteer_panel_view.dart';
import '../../features/volunteers/views/volunteers_view.dart';
import '../safety/camouflage_screen.dart';
import '../safety/safety_controller.dart';
import '../widgets/scaffold_with_nav_bar.dart';
import 'app_routes.dart';

/// Construtor central do `GoRouter` com:
/// - Interceptação imediata para Tela Camuflada ao acionar Saída Rápida.
/// - `StatefulShellRoute` preservando o estado das 4 abas principais.
/// - Guards de autorização para `USER`, `VOLUNTARIA` e `ADMIN`.
class AppRouter {
  const AppRouter._();

  /// Rota padrão pós-login de acordo com a role retornada por `/auth/login`.
  static String defaultDestinationForRole(UserRole role) {
    return switch (role) {
      UserRole.admin => AppRoutes.painelAdmin,
      UserRole.voluntaria => AppRoutes.painelVoluntaria,
      UserRole.user => AppRoutes.meuApoio,
    };
  }

  /// Resolve o destino pós-login priorizando um `redirectTo` interno válido.
  static String resolvePostLoginDestination({
    required UserRole role,
    String? redirectTo,
  }) {
    if (redirectTo != null &&
        redirectTo.startsWith('/') &&
        !redirectTo.startsWith('//') &&
        redirectTo != AppRoutes.camuflagem &&
        redirectTo != AppRoutes.login) {
      return redirectTo;
    }
    return defaultDestinationForRole(role);
  }

  /// Regra pura de redirecionamento, exposta para facilitar testes unitários.
  static String? evaluateRedirect({
    required String location,
    required bool isCamouflaged,
    required bool isAuthenticated,
    required UserRole? role,
  }) {
    if (isCamouflaged) {
      return location == AppRoutes.camuflagem ? null : AppRoutes.camuflagem;
    }

    if (location == AppRoutes.camuflagem) {
      return AppRoutes.inicio;
    }

    if (location.startsWith(AppRoutes.painelAdmin)) {
      if (!isAuthenticated) {
        final String encoded = Uri.encodeQueryComponent(location);
        return '${AppRoutes.login}?redirectTo=$encoded';
      }
      if (role != UserRole.admin) {
        return AppRoutes.inicio;
      }
    }

    if (location.startsWith(AppRoutes.painelVoluntaria)) {
      if (!isAuthenticated) {
        final String encoded = Uri.encodeQueryComponent(location);
        return '${AppRoutes.login}?redirectTo=$encoded';
      }
      if (role == UserRole.admin) {
        return AppRoutes.painelAdmin;
      }
      if (role == UserRole.user) {
        return AppRoutes.meuApoio;
      }
    }

    return null;
  }

  static GoRouter create({
    required SessionRepository sessionRepository,
    required SafetyController safetyController,
    String initialLocation = AppRoutes.inicio,
  }) {
    final Listenable refreshListenable = Listenable.merge(<Listenable>[
      sessionRepository,
      safetyController,
    ]);

    return GoRouter(
      initialLocation: initialLocation,
      refreshListenable: refreshListenable,
      redirect: (BuildContext context, GoRouterState state) {
        return evaluateRedirect(
          location: state.uri.path,
          isCamouflaged: safetyController.isCamouflaged,
          isAuthenticated: sessionRepository.isAuthenticated,
          role: sessionRepository.currentRole,
        );
      },
      routes: <RouteBase>[
        GoRoute(
          path: AppRoutes.onboarding,
          builder: (BuildContext context, GoRouterState state) =>
              const OnboardingView(),
        ),
        GoRoute(
          path: AppRoutes.camuflagem,
          builder: (BuildContext context, GoRouterState state) {
            return CamouflageScreen(
              onUnlockRequested: safetyController.exitCamouflage,
            );
          },
        ),
        StatefulShellRoute.indexedStack(
          builder: (
            BuildContext context,
            GoRouterState state,
            StatefulNavigationShell navigationShell,
          ) {
            return ScaffoldWithNavBar(navigationShell: navigationShell);
          },
          branches: <StatefulShellBranch>[
            StatefulShellBranch(
              routes: <RouteBase>[
                GoRoute(
                  path: AppRoutes.inicio,
                  builder: (BuildContext context, GoRouterState state) =>
                      const HomeView(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: <RouteBase>[
                GoRoute(
                  path: AppRoutes.mapa,
                  builder: (BuildContext context, GoRouterState state) =>
                      const MapView(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: <RouteBase>[
                GoRoute(
                  path: AppRoutes.voluntarias,
                  builder: (BuildContext context, GoRouterState state) =>
                      const VolunteersView(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: <RouteBase>[
                GoRoute(
                  path: AppRoutes.meuApoio,
                  builder: (BuildContext context, GoRouterState state) =>
                      const MySupportView(),
                ),
              ],
            ),
          ],
        ),
        GoRoute(
          path: AppRoutes.triagem,
          builder: (BuildContext context, GoRouterState state) =>
              const TriageView(),
        ),
        GoRoute(
          path: AppRoutes.login,
          builder: (BuildContext context, GoRouterState state) => LoginView(
            redirectTo: state.uri.queryParameters['redirectTo'],
            passwordResetSuccess: state.uri.queryParameters['redefinida'] == '1',
          ),
        ),
        GoRoute(
          path: AppRoutes.redefinirSenha,
          builder: (BuildContext context, GoRouterState state) =>
              ResetPasswordView(
            initialToken: state.uri.queryParameters['token'],
          ),
        ),
        GoRoute(
          path: AppRoutes.cadastroUsuaria,
          builder: (BuildContext context, GoRouterState state) =>
              RegisterUserView(
            redirectTo: state.uri.queryParameters['redirectTo'],
          ),
        ),
        GoRoute(
          path: AppRoutes.cadastroVoluntaria,
          builder: (BuildContext context, GoRouterState state) =>
              const RegisterVolunteerView(),
        ),
        GoRoute(
          path: AppRoutes.painelVoluntaria,
          builder: (BuildContext context, GoRouterState state) =>
              const VolunteerPanelView(),
        ),
        GoRoute(
          path: AppRoutes.painelAdmin,
          builder: (BuildContext context, GoRouterState state) =>
              const AdminPanelView(),
        ),
        GoRoute(
          path: AppRoutes.rodaDeConversa,
          builder: (BuildContext context, GoRouterState state) =>
              const CommunityView(),
        ),
        GoRoute(
          path: AppRoutes.quemSomos,
          builder: (BuildContext context, GoRouterState state) =>
              const AboutView(),
        ),
      ],
    );
  }
}
