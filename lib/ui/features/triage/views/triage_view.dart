import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../data/repositories/support_network_repository.dart';
import '../../../../data/services/external_launcher_service.dart';
import '../../../../domain/constants/support_catalog.dart';
import '../../../../domain/models/support_result_item.dart';
import '../../../../domain/models/triage_models.dart';
import '../../../../domain/use_cases/triage_engine.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/emergency_banner.dart';
import '../../../core/widgets/empty_state_view.dart';
import '../../../core/widgets/quick_exit_button.dart';
import '../../../core/widgets/status_banner.dart';
import '../view_models/triage_view_model.dart';
import '../widgets/support_result_card.dart';

/// Tela de Triagem Guiada (EP-04): 9 perguntas Sim/Não → orientação → busca por cidade/bairro.
class TriageView extends StatefulWidget {
  const TriageView({super.key});

  @override
  State<TriageView> createState() => _TriageViewState();
}

class _TriageViewState extends State<TriageView> {
  late final TriageViewModel _viewModel;
  final TextEditingController _bairroController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _viewModel = TriageViewModel(
      networkRepository: context.read<SupportNetworkRepository>(),
    );
    _viewModel.loadNetwork();
  }

  @override
  void dispose() {
    _bairroController.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Buscar apoio'),
        actions: const <Widget>[
          Padding(
            padding: EdgeInsets.only(right: 12),
            child: QuickExitButton(compact: true),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: _viewModel,
        builder: (BuildContext context, _) {
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            children: <Widget>[
              if (_viewModel.isFromCache) ...<Widget>[
                StatusBanner(
                  title: 'Modo offline ativo',
                  message:
                      'Exibindo serviços salvos em ${SupportCatalog.formatDateBr(_viewModel.cachedAt)}. Conecte-se para atualizar.',
                  type: StatusBannerType.info,
                ),
                const SizedBox(height: 14),
              ],
              if (!_viewModel.hasOutcome)
                _QuestionCard(viewModel: _viewModel)
              else
                _OutcomeAndSearchSection(
                  viewModel: _viewModel,
                  bairroController: _bairroController,
                ),
              const SizedBox(height: 22),
              const EmergencyBanner(),
            ],
          );
        },
      ),
    );
  }
}

class _QuestionCard extends StatelessWidget {
  const _QuestionCard({required this.viewModel});

  final TriageViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final TriageQuestion question = viewModel.currentQuestion;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Text(
                  'Pergunta ${viewModel.stepNumber}',
                  key: const Key('triage_step_label'),
                  style: text.labelMedium?.copyWith(
                    color: AppColors.coralDark,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (viewModel.canGoBack)
                  TextButton.icon(
                    onPressed: viewModel.restart,
                    icon: const Icon(Icons.restart_alt_rounded, size: 18),
                    label: const Text('Recomeçar'),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: viewModel.progress,
                minHeight: 8,
                semanticsLabel: 'Progresso da triagem',
                backgroundColor: AppColors.lilasClaro,
                valueColor:
                    const AlwaysStoppedAnimation<Color>(AppColors.roxoEscuro),
              ),
            ),
            const SizedBox(height: 20),
            Semantics(
              container: true,
              liveRegion: true,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: Column(
                  key: ValueKey<String>(question.id),
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      question.texto,
                      style: text.headlineMedium?.copyWith(fontSize: 22),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      question.ajuda,
                      style: text.bodyLarge?.copyWith(
                        color: AppColors.textoSuave,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: <Widget>[
                Expanded(
                  child: AppCoralButton(
                    key: const Key('triage_answer_yes'),
                    label: 'Sim',
                    fullWidth: true,
                    onPressed: () => viewModel.answer(yes: true),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AppOutlineButton(
                    key: const Key('triage_answer_no'),
                    label: 'Não',
                    fullWidth: true,
                    onPressed: () => viewModel.answer(yes: false),
                  ),
                ),
              ],
            ),
            if (viewModel.canGoBack) ...<Widget>[
              const SizedBox(height: 12),
              TextButton.icon(
                key: const Key('triage_go_back'),
                onPressed: viewModel.goBack,
                icon: const Icon(Icons.arrow_back_rounded, size: 18),
                label: const Text('Voltar à pergunta anterior'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _OutcomeAndSearchSection extends StatelessWidget {
  const _OutcomeAndSearchSection({
    required this.viewModel,
    required this.bairroController,
  });

  final TriageViewModel viewModel;
  final TextEditingController bairroController;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final TriageOutcome outcome = viewModel.outcome!;
    final ExternalLauncherService launcher =
        context.read<ExternalLauncherService>();
    final TriageSearchOutput? search = viewModel.searchOutput;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        // Card de orientação (com destaque urgente quando risco imediato)
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: outcome.urgente ? AppColors.erroFundo : AppColors.lilasClaro,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: outcome.urgente ? AppColors.erro : AppColors.roxoClaro,
              width: outcome.urgente ? 1.8 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              if (outcome.urgente) ...<Widget>[
                Row(
                  children: <Widget>[
                    const Icon(
                      Icons.warning_amber_rounded,
                      color: AppColors.erro,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Atendimento urgente',
                      style: text.labelMedium?.copyWith(
                        color: AppColors.erro,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
              ],
              Text(
                outcome.titulo,
                key: const Key('triage_outcome_title'),
                style: text.headlineMedium?.copyWith(
                  color: outcome.urgente
                      ? AppColors.erro
                      : AppColors.roxoEscuro,
                ),
              ),
              const SizedBox(height: 8),
              Text(outcome.texto, style: text.bodyLarge),
              if (outcome.urgente) ...<Widget>[
                const SizedBox(height: 16),
                AppCoralButton(
                  key: const Key('triage_urgent_190'),
                  label: 'Ligar agora para o 190',
                  icon: Icons.call_rounded,
                  fullWidth: true,
                  onPressed: () => launcher.dialPhone('190'),
                ),
              ],
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: <Widget>[
                  TextButton.icon(
                    onPressed: viewModel.goBack,
                    icon: const Icon(Icons.arrow_back_rounded, size: 18),
                    label: const Text('Voltar'),
                  ),
                  TextButton.icon(
                    onPressed: () {
                      bairroController.clear();
                      viewModel.setBairro('');
                      viewModel.restart();
                    },
                    icon: const Icon(Icons.restart_alt_rounded, size: 18),
                    label: const Text('Recomeçar'),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // Formulário Município + Bairro
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Ver serviços perto de você',
                  style: text.titleMedium?.copyWith(
                    color: AppColors.roxoEscuro,
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  key: const Key('triage_municipio_dropdown'),
                  initialValue: viewModel.selectedMunicipio,
                  decoration: InputDecoration(
                    labelText: 'Município',
                    errorText: viewModel.municipioValidationError,
                  ),
                  hint: const Text('Escolha seu município'),
                  items: viewModel.availableMunicipios
                      .map<DropdownMenuItem<String>>(
                        (String city) => DropdownMenuItem<String>(
                          value: city,
                          child: Text(city),
                        ),
                      )
                      .toList(),
                  onChanged: (String? value) {
                    viewModel.selectMunicipio(value);
                    bairroController.clear();
                    viewModel.setBairro('');
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  key: const Key('triage_bairro_input'),
                  controller: bairroController,
                  decoration: const InputDecoration(
                    labelText: 'Bairro (opcional)',
                    hintText: 'Ex.: Boa Vista, Santo Amaro…',
                  ),
                  onChanged: viewModel.setBairro,
                ),
                if (viewModel.suggestedBairros.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: viewModel.suggestedBairros
                        .take(6)
                        .map<Widget>(
                          (String b) => ActionChip(
                            label: Text(b),
                            onPressed: () {
                              bairroController.text = b;
                              viewModel.setBairro(b);
                            },
                          ),
                        )
                        .toList(),
                  ),
                ],
                const SizedBox(height: 16),
                AppDarkButton(
                  key: const Key('triage_search_button'),
                  label: 'Ver serviços disponíveis',
                  icon: Icons.search_rounded,
                  isLoading: viewModel.isLoadingNetwork,
                  fullWidth: true,
                  onPressed: viewModel.searchServices,
                ),
              ],
            ),
          ),
        ),

        if (viewModel.networkError != null && search == null) ...<Widget>[
          const SizedBox(height: 14),
          StatusBanner(
            title: 'Sem conexão com o servidor',
            message: viewModel.networkError,
            type: StatusBannerType.error,
            action: AppOutlineButton(
              label: 'Tentar novamente',
              onPressed: () => viewModel.loadNetwork(forceRefresh: true),
            ),
          ),
        ],

        if (search != null) ...<Widget>[
          const SizedBox(height: 20),
          Text(
            search.summary,
            key: const Key('triage_results_summary'),
            style: text.titleSmall?.copyWith(color: AppColors.roxoEscuro),
          ),
          const SizedBox(height: 12),
          if (search.items.isEmpty)
            EmptyStateView(
              icon: Icons.support_agent_rounded,
              title: 'Ainda não encontramos esse serviço na sua cidade.',
              message:
                  'Ligue para o 180: a Central de Atendimento à Mulher orienta sobre a rede de apoio do seu município, 24 horas e de graça.',
              action: AppCoralButton(
                label: 'Ligar para o 180',
                icon: Icons.call_rounded,
                onPressed: () => launcher.dialPhone('180'),
              ),
            )
          else
            for (final SupportResultItem item in search.items) ...<Widget>[
              SupportResultCard(
                item: item,
                onOpenMap: item.isUnit && item.hasCoordinates
                    ? () => context.go(AppRoutes.mapa)
                    : null,
              ),
              const SizedBox(height: 12),
            ],
        ],
      ],
    );
  }
}
