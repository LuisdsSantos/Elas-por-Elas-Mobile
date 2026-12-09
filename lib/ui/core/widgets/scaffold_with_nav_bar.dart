import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../data/repositories/session_repository.dart';
import '../../../domain/models/user_role.dart';
import '../router/app_routes.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import 'quick_exit_button.dart';

/// Estrutura persistente das 4 abas principais com barra superior segura
/// (logo, atalho dinâmico de conta por role e Saída Rápida sempre acessível).
class ScaffoldWithNavBar extends StatelessWidget {
  const ScaffoldWithNavBar({
    super.key,
    required this.navigationShell,
  });

  final StatefulNavigationShell navigationShell;

  void _onSelectTab(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final SessionRepository session = context.watch<SessionRepository>();

    final (String accountLabel, String accountRoute, IconData accountIcon) =
        switch (session.currentRole) {
      UserRole.admin => (
          'Admin',
          AppRoutes.painelAdmin,
          Icons.admin_panel_settings_outlined,
        ),
      UserRole.voluntaria => (
          'Painel',
          AppRoutes.painelVoluntaria,
          Icons.volunteer_activism_outlined,
        ),
      UserRole.user => (
          'Meu apoio (${session.currentUser?.firstName ?? 'Conta'})',
          AppRoutes.meuApoio,
          Icons.person_outline_rounded,
        ),
      null => (
          'Entrar',
          AppRoutes.login,
          Icons.login_rounded,
        ),
    };

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Elas por Elas',
          style: AppTypography.brandLogo(fontSize: 21),
        ),
        actions: [
          IconButton(
            tooltip: accountLabel,
            onPressed: () => context.push(accountRoute),
            icon: Icon(accountIcon, color: AppColors.roxoEscuro),
          ),
          const Padding(
            padding: EdgeInsets.only(right: 12),
            child: QuickExitButton(),
          ),
        ],
      ),
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: _onSelectTab,
        destinations: const <NavigationDestination>[
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Início',
          ),
          NavigationDestination(
            icon: Icon(Icons.map_outlined),
            selectedIcon: Icon(Icons.map_rounded),
            label: 'Mapa',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outline_rounded),
            selectedIcon: Icon(Icons.people_rounded),
            label: 'Voluntárias',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_outline_rounded),
            selectedIcon: Icon(Icons.favorite_rounded),
            label: 'Meu apoio',
          ),
        ],
      ),
    );
  }
}
