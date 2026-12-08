import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../data/repositories/session_repository.dart';
import '../../core/router/app_routes.dart';
import '../../core/safety/location_privacy_dialog.dart';
import '../../core/safety/safety_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_buttons.dart';
import '../../core/widgets/emergency_banner.dart';
import '../../core/widgets/status_banner.dart';

/// Tela inicial da Sprint 1 demonstrando o Design System, aviso de sessão,
/// acesso sem login, controles de privacidade e canais de emergência 190/180/188.
class Sprint1HomeView extends StatelessWidget {
  const Sprint1HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final SessionRepository session = context.watch<SessionRepository>();
    final SafetyController safety = context.watch<SafetyController>();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      children: [
        if (session.sessionNotice != null) ...[
          StatusBanner(
            title: 'Aviso de sessão',
            message: session.sessionNotice,
            type: StatusBannerType.warning,
            action: AppOutlineButton(
              label: 'Entrar novamente',
              onPressed: () {
                session.consumeNotice();
                context.push(AppRoutes.login);
              },
            ),
          ),
          const SizedBox(height: 16),
        ],
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.lilasClaro,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.branco,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.verified_user_outlined,
                      size: 16,
                      color: AppColors.roxoEscuro,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Você está em um espaço seguro',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.roxoEscuro,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Bem-vinda,\ncomo podemos te ajudar?',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text(
                'Você não precisa criar conta nem contar sua história. '
                'Escolha um caminho abaixo no seu tempo.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  AppCoralButton(
                    label: 'Responder formulário',
                    icon: Icons.assignment_outlined,
                    onPressed: () => context.push(AppRoutes.triagem),
                  ),
                  AppDarkButton(
                    label: 'Ver postos próximos',
                    icon: Icons.location_on_outlined,
                    onPressed: () => context.go(AppRoutes.mapa),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Segurança e privacidade no celular',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.roxoEscuro,
                      ),
                ),
                const SizedBox(height: 6),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Ocultar tela nos apps recentes'),
                  subtitle: const Text(
                    'Exibe uma tela neutra ao trocar de aplicativo.',
                  ),
                  value: safety.privacyShieldEnabled,
                  onChanged: safety.setPrivacyShieldEnabled,
                ),
                const SizedBox(height: 6),
                AppOutlineButton(
                  label: 'Como usamos sua localização',
                  icon: Icons.shield_outlined,
                  fullWidth: true,
                  onPressed: () => LocationPrivacyDialog.show(context),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        const EmergencyBanner(),
      ],
    );
  }
}
