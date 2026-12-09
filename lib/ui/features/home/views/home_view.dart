import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../data/repositories/session_repository.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/safety/location_privacy_dialog.dart';
import '../../../core/safety/safety_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/emergency_banner.dart';
import '../../../core/widgets/status_banner.dart';

/// Hub inicial completo do aplicativo (US-03.2), fiel a `html/inicio.html`.
class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  final PageController _stepsController = PageController(viewportFraction: 0.92);
  int _currentStep = 0;

  static const List<_FormStepInfo> _formSteps = <_FormStepInfo>[
    _FormStepInfo(
      number: '01',
      title: 'Responda sim ou não',
      description:
          'O formulário faz perguntas simples, uma de cada vez. Não pedimos relatos nem detalhes sobre o que aconteceu.',
    ),
    _FormStepInfo(
      number: '02',
      title: 'Descubra o apoio ideal',
      description:
          'Pelas suas respostas, indicamos o tipo de apoio para o seu caso e os serviços disponíveis na sua cidade.',
    ),
    _FormStepInfo(
      number: '03',
      title: 'Escolha quem vai te atender',
      description:
          'Compare os perfis das profissionais verificadas e veja os serviços públicos e modalidades de cada um.',
    ),
    _FormStepInfo(
      number: '04',
      title: 'Entre em contato no seu tempo',
      description:
          'Use os contatos indicados quando se sentir pronta. Você decide quando e como começar.',
    ),
  ];

  @override
  void dispose() {
    _stepsController.dispose();
    super.dispose();
  }

  void _showChatComingSoonDialog() {
    showDialog<void>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        icon: const Icon(
          Icons.forum_outlined,
          size: 34,
          color: AppColors.roxoEscuro,
        ),
        title: const Text('Roda de conversa em breve'),
        content: const Text(
          'A Roda de conversa anônima e moderada em tempo real está prevista '
          'para a próxima fase do servidor.\n\n'
          'Se quiser conversar agora com alguém, ligue gratuitamente para o 180 '
          '(Central da Mulher) ou 188 (CVV — apoio emocional 24h).',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Entendi'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final SessionRepository session = context.watch<SessionRepository>();
    final SafetyController safety = context.watch<SafetyController>();
    final TextTheme text = Theme.of(context).textTheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      children: <Widget>[
        if (session.sessionNotice != null) ...<Widget>[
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

        // Banner de boas-vindas
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.lilasClaro,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.branco,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          const Icon(
                            Icons.verified_user_outlined,
                            size: 15,
                            color: AppColors.roxoEscuro,
                          ),
                          const SizedBox(width: 5),
                          Flexible(
                            child: Text(
                              'Você está em um espaço seguro',
                              style: text.bodySmall?.copyWith(
                                color: AppColors.roxoEscuro,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Bem-vinda,\ncomo podemos te ajudar?',
                      style: text.headlineMedium,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Escolha um caminho abaixo. Você pode voltar aqui quando quiser, no seu tempo.',
                      style: text.bodyMedium,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Image.asset(
                'assets/img/icone-ajuda.png',
                width: 64,
                height: 64,
                excludeFromSemantics: true,
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Grid dos 4 caminhos principais
        Text('Por onde começar', style: text.titleLarge),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 0.92,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: <Widget>[
            _PathCard(
              key: const Key('home_path_triage'),
              icon: Icons.assignment_turned_in_outlined,
              title: 'Formulário',
              description: 'Descubra qual serviço é ideal para você.',
              ctaLabel: 'Responder',
              isCoral: true,
              onTap: () => context.push(AppRoutes.triagem),
            ),
            _PathCard(
              key: const Key('home_path_map'),
              icon: Icons.location_on_outlined,
              title: 'Postos próximos',
              description: 'Delegacias e centros de apoio no mapa.',
              ctaLabel: 'Ver mapa',
              isCoral: false,
              onTap: () => context.go(AppRoutes.mapa),
            ),
            _PathCard(
              key: const Key('home_path_volunteers'),
              icon: Icons.people_outline_rounded,
              title: 'Voluntárias',
              description: 'Psicólogas, advogadas e saúde gratuitas.',
              ctaLabel: 'Conhecer',
              isCoral: false,
              onTap: () => context.go(AppRoutes.voluntarias),
            ),
            _PathCard(
              key: const Key('home_path_chat'),
              icon: Icons.forum_outlined,
              title: 'Roda de conversa',
              description: 'Espaço anônimo e moderado entre mulheres.',
              ctaLabel: 'Saiba mais',
              badge: 'Fase 2',
              isCoral: true,
              onTap: _showChatComingSoonDialog,
            ),
          ],
        ),
        const SizedBox(height: 24),

        // Carrossel "Sobre o Formulário — Passo a Passo"
        Text('Sobre o Formulário', style: text.titleLarge),
        const SizedBox(height: 4),
        Text(
          'Passo a passo simples, sem coletar relatos.',
          style: text.bodyMedium?.copyWith(color: AppColors.textoSuave),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 156,
          child: PageView.builder(
            controller: _stepsController,
            itemCount: _formSteps.length,
            onPageChanged: (int index) => setState(() => _currentStep = index),
            itemBuilder: (BuildContext context, int index) {
              final _FormStepInfo step = _formSteps[index];
              return Padding(
                padding: const EdgeInsets.only(right: 10),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.superficieSuave,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.roxoClaro),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.coralDark,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          step.number,
                          style: text.labelLarge,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              step.title,
                              style: text.titleMedium?.copyWith(
                                color: AppColors.roxoEscuro,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              step.description,
                              style: text.bodyMedium,
                              maxLines: 4,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List<Widget>.generate(_formSteps.length, (int i) {
            final bool active = i == _currentStep;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: active ? 22 : 8,
              height: 8,
              decoration: BoxDecoration(
                color: active ? AppColors.roxoEscuro : AppColors.roxoClaro,
                borderRadius: BorderRadius.circular(999),
              ),
            );
          }),
        ),
        const SizedBox(height: 24),

        // O que esperar do atendimento
        Text(
          'O que esperar do atendimento',
          style: text.titleLarge?.copyWith(color: AppColors.coralDark),
        ),
        const SizedBox(height: 12),
        const _ExpectTile(
          icon: Icons.favorite_outline_rounded,
          title: 'Gratuidade',
          body:
              'Todos os atendimentos são voluntários e 100% gratuitos pelo tempo que durarem.',
        ),
        const SizedBox(height: 10),
        const _ExpectTile(
          icon: Icons.explore_outlined,
          title: 'Autonomia',
          body:
              'Você decide quando iniciar ou interromper o atendimento, no seu tempo e sem pressão.',
        ),
        const SizedBox(height: 10),
        const _ExpectTile(
          icon: Icons.shield_outlined,
          title: 'Segurança',
          body:
              'Priorizamos sua privacidade. Não pedimos relatos nem dados sobre agressores.',
        ),
        const SizedBox(height: 20),

        // Privacidade e institucional
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Segurança e informações',
                  style: text.titleMedium?.copyWith(
                    color: AppColors.roxoEscuro,
                  ),
                ),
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
                const SizedBox(height: 10),
                AppOutlineButton(
                  label: 'Quem somos e Perguntas frequentes',
                  icon: Icons.info_outline_rounded,
                  fullWidth: true,
                  onPressed: () => context.push(AppRoutes.quemSomos),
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

class _FormStepInfo {
  const _FormStepInfo({
    required this.number,
    required this.title,
    required this.description,
  });

  final String number;
  final String title;
  final String description;
}

class _PathCard extends StatelessWidget {
  const _PathCard({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    required this.ctaLabel,
    required this.isCoral,
    required this.onTap,
    this.badge,
  });

  final IconData icon;
  final String title;
  final String description;
  final String ctaLabel;
  final bool isCoral;
  final VoidCallback onTap;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final Color bg = isCoral ? AppColors.coralSoft : AppColors.lilasClaro;
    final Color accent = isCoral ? AppColors.marrom : AppColors.roxoEscuro;
    final TextTheme text = Theme.of(context).textTheme;

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.branco,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icon, color: accent, size: 22),
                  ),
                  if (badge != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: accent,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        badge!,
                        style: text.bodySmall?.copyWith(
                          color: AppColors.branco,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                title,
                style: text.titleSmall?.copyWith(color: accent),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Expanded(
                child: Text(
                  description,
                  style: text.bodySmall?.copyWith(color: AppColors.texto),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Row(
                children: <Widget>[
                  Text(
                    ctaLabel,
                    style: text.labelMedium?.copyWith(
                      color: accent,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(Icons.arrow_forward_rounded, size: 15, color: accent),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ExpectTile extends StatelessWidget {
  const _ExpectTile({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.branco,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.roxoClaro),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              color: AppColors.coralSoft,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppColors.coralDark, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: text.titleSmall?.copyWith(color: AppColors.roxoEscuro),
                ),
                const SizedBox(height: 4),
                Text(body, style: text.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
