import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../data/services/local_cache_service.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/emergency_banner.dart';
import '../../../core/widgets/quick_exit_button.dart';

/// Tela de Boas-Vindas (US-03.1) sem barreira de login.
///
/// Permite acesso imediato a quem busca ajuda ("Quero buscar ajuda")
/// ou encaminhamento para profissionais ("Quero ser voluntária").
class OnboardingView extends StatelessWidget {
  const OnboardingView({super.key});

  Future<void> _completeAndGo(BuildContext context, String route) async {
    await context.read<LocalCacheService>().setOnboardingCompleted(true);
    if (context.mounted) {
      context.go(route);
    }
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Elas por Elas',
          style: AppTypography.brandLogo(),
        ),
        actions: const <Widget>[
          Padding(
            padding: EdgeInsets.only(right: 12),
            child: QuickExitButton(),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: <Widget>[
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.lilasClaro,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Center(
                    child: Image.asset(
                      'assets/img/hero-punhos.png',
                      height: 150,
                      semanticLabel:
                          'Ilustração de três punhos erguidos de mulheres diversas cercados por flores',
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Você não está sozinha nessa',
                    style: text.displayLarge?.copyWith(fontSize: 28),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Você não precisa saber por onde começar nem criar conta. '
                    'Encontre serviços públicos e profissionais voluntárias em Pernambuco.',
                    style: text.bodyLarge,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            _OnboardingChoiceCard(
              key: const Key('onboarding_seek_help_card'),
              assetPath: 'assets/img/icone-ajuda.png',
              title: 'Quero buscar ajuda',
              description:
                  'Entre direto, sem cadastro. Descubra o apoio ideal, localize postos próximos e fale com voluntárias gratuitas.',
              accentColor: AppColors.coralDark,
              backgroundColor: AppColors.coralSoft,
              onTap: () => _completeAndGo(context, AppRoutes.inicio),
            ),
            const SizedBox(height: 14),
            _OnboardingChoiceCard(
              key: const Key('onboarding_volunteer_card'),
              assetPath: 'assets/img/icone-voluntaria.png',
              title: 'Quero ser voluntária',
              description:
                  'Psicólogas, advogadas, assistentes sociais e profissionais da saúde podem acolher mulheres gratuitamente.',
              accentColor: AppColors.roxoEscuro,
              backgroundColor: AppColors.lilasClaro,
              onTap: () async {
                await context
                    .read<LocalCacheService>()
                    .setOnboardingCompleted(true);
                if (context.mounted) {
                  context.go(AppRoutes.inicio);
                  context.push(AppRoutes.cadastroVoluntaria);
                }
              },
            ),
            const SizedBox(height: 16),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                TextButton(
                  onPressed: () async {
                    await context
                        .read<LocalCacheService>()
                        .setOnboardingCompleted(true);
                    if (context.mounted) {
                      context.go(AppRoutes.inicio);
                      context.push(AppRoutes.login);
                    }
                  },
                  child: const Text('Já tenho conta'),
                ),
                const ExcludeSemantics(child: Text(' · ')),
                TextButton(
                  onPressed: () => context.push(AppRoutes.quemSomos),
                  child: const Text('Quem somos'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const EmergencyBanner(),
          ],
        ),
      ),
    );
  }
}

class _OnboardingChoiceCard extends StatelessWidget {
  const _OnboardingChoiceCard({
    super.key,
    required this.assetPath,
    required this.title,
    required this.description,
    required this.accentColor,
    required this.backgroundColor,
    required this.onTap,
  });

  final String assetPath;
  final String title;
  final String description;
  final Color accentColor;
  final Color backgroundColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    return Material(
      color: AppColors.branco,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: accentColor.withAlpha(110), width: 1.5),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: 56,
                height: 56,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: backgroundColor,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Image.asset(assetPath, excludeFromSemantics: true),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      title,
                      style: text.titleMedium?.copyWith(color: accentColor),
                    ),
                    const SizedBox(height: 4),
                    Text(description, style: text.bodyMedium),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(Icons.arrow_forward_rounded, color: accentColor),
            ],
          ),
        ),
      ),
    );
  }
}
