import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../data/repositories/session_repository.dart';
import '../../../domain/models/user_role.dart';
import '../../features/shell/feature_placeholder_view.dart';
import '../../features/shell/sprint1_home_view.dart';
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
                      const Sprint1HomeView(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: <RouteBase>[
                GoRoute(
                  path: AppRoutes.mapa,
                  builder: (BuildContext context, GoRouterState state) =>
                      const FeaturePlaceholderView(
                    title: 'Postos próximos',
                    subtitle:
                        'Mapa interativo com seed V4 de Pernambuco, origem manual e rotas OSRM (Sprint 3 · EP-05).',
                    icon: Icons.map_outlined,
                  ),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: <RouteBase>[
                GoRoute(
                  path: AppRoutes.voluntarias,
                  builder: (BuildContext context, GoRouterState state) =>
                      const FeaturePlaceholderView(
                    title: 'Rede de voluntárias',
                    subtitle:
                        'Diretório de profissionais verificadas com filtros por área, município e modalidade (Sprint 2 · EP-06).',
                    icon: Icons.people_outline_rounded,
                  ),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: <RouteBase>[
                GoRoute(
                  path: AppRoutes.meuApoio,
                  builder: (BuildContext context, GoRouterState state) =>
                      const FeaturePlaceholderView(
                    title: 'Meu apoio',
                    subtitle:
                        'Seus serviços públicos e profissionais favoritos salvos na conta (Sprint 4 · EP-07).',
                    icon: Icons.favorite_outline_rounded,
                  ),
                ),
              ],
            ),
          ],
        ),
        GoRoute(
          path: AppRoutes.triagem,
          builder: (BuildContext context, GoRouterState state) =>
              const FeaturePlaceholderView(
            title: 'Formulário de acolhimento',
            subtitle:
                'Árvore de decisão com 9 perguntas Sim/Não sem coleta de relatos (Sprint 2 · EP-04).',
            icon: Icons.assignment_outlined,
            standalone: true,
          ),
        ),
        GoRoute(
          path: AppRoutes.login,
          builder: (BuildContext context, GoRouterState state) =>
              FeaturePlaceholderView(
            title: 'Acessar conta',
            subtitle: state.uri.queryParameters['redirectTo'] != null
                ? 'Entre para continuar para ${state.uri.queryParameters['redirectTo']}. (Sprint 4 · EP-07)'
                : 'Login unificado para usuárias, voluntárias e administradoras (Sprint 4 · EP-07).',
            icon: Icons.lock_outline_rounded,
            standalone: true,
          ),
        ),
        GoRoute(
          path: AppRoutes.painelVoluntaria,
          builder: (BuildContext context, GoRouterState state) =>
              const FeaturePlaceholderView(
            title: 'Painel da voluntária',
            subtitle:
                'Gestão de perfil, disponibilidade, guias e conta (Sprint 4 · EP-08).',
            icon: Icons.volunteer_activism_outlined,
            standalone: true,
          ),
        ),
        GoRoute(
          path: AppRoutes.painelAdmin,
          builder: (BuildContext context, GoRouterState state) =>
              const FeaturePlaceholderView(
            title: 'Painel administrativo',
            subtitle:
                'Gestão de pontos de apoio com Map Picker interativo (Sprint 5 · EP-09).',
            icon: Icons.admin_panel_settings_outlined,
            standalone: true,
          ),
        ),
        GoRoute(
          path: AppRoutes.quemSomos,
          builder: (BuildContext context, GoRouterState state) =>
              const FeaturePlaceholderView(
            title: 'Quem somos',
            subtitle:
                'Princípios, limites da plataforma e perguntas frequentes (Sprint 2 · EP-03).',
            icon: Icons.info_outline_rounded,
            standalone: true,
          ),
        ),
      ],
    );
  }
}
