import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../data/models/profissional_model.dart';
import '../../../../data/repositories/support_network_repository.dart';
import '../../../../data/services/external_launcher_service.dart';
import '../../../../domain/constants/support_catalog.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/empty_state_view.dart';
import '../../../core/widgets/error_retry_view.dart';
import '../../../core/widgets/status_banner.dart';
import '../view_models/volunteers_view_model.dart';
import '../widgets/volunteer_card.dart';
import '../widgets/volunteer_detail_sheet.dart';

/// Aba "Voluntárias" — diretório de profissionais verificadas (EP-06).
class VolunteersView extends StatefulWidget {
  const VolunteersView({super.key});

  @override
  State<VolunteersView> createState() => _VolunteersViewState();
}

class _VolunteersViewState extends State<VolunteersView> {
  late final VolunteersViewModel _viewModel;
  final TextEditingController _searchController = TextEditingController();

  static const List<String> _featuredAreas = <String>[
    'PSICOLOGIA',
    'DIREITO',
    'SERVICO_SOCIAL',
    'SAUDE',
    'CARREIRA',
  ];

  @override
  void initState() {
    super.initState();
    _viewModel = VolunteersViewModel(
      networkRepository: context.read<SupportNetworkRepository>(),
    );
    _viewModel.load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final ExternalLauncherService launcher =
        context.read<ExternalLauncherService>();

    return ListenableBuilder(
      listenable: _viewModel,
      builder: (BuildContext context, _) {
        if (_viewModel.isLoading && _viewModel.totalCount == 0) {
          return const Center(child: CircularProgressIndicator());
        }

        if (_viewModel.errorMessage != null && _viewModel.totalCount == 0) {
          return ErrorRetryView(
            message: _viewModel.errorMessage!,
            onRetry: () => _viewModel.load(forceRefresh: true),
          );
        }

        final List<ProfissionalModel> items = _viewModel.filteredVolunteers;

        return RefreshIndicator(
          onRefresh: () => _viewModel.load(forceRefresh: true),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            children: <Widget>[
              Text('Rede de voluntárias', style: text.headlineMedium),
              const SizedBox(height: 4),
              Text(
                '${_viewModel.totalCount} '
                '${_viewModel.totalCount == 1 ? 'profissional verificada' : 'profissionais verificadas'}'
                ' · ${_viewModel.activeAreasCount} '
                '${_viewModel.activeAreasCount == 1 ? 'área' : 'áreas'}',
                key: const Key('volunteers_stats_label'),
                style: text.bodyMedium?.copyWith(color: AppColors.textoSuave),
              ),
              const SizedBox(height: 14),
              if (_viewModel.isFromCache) ...<Widget>[
                StatusBanner(
                  type: StatusBannerType.info,
                  title: 'Exibindo dados salvos offline',
                  message:
                      'Última atualização em ${SupportCatalog.formatDateBr(_viewModel.cachedAt)}. Puxe para atualizar.',
                ),
                const SizedBox(height: 12),
              ],

              // Busca textual
              TextField(
                key: const Key('volunteers_search_input'),
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Buscar por nome, especialidade ou serviço',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _viewModel.searchQuery.isNotEmpty
                      ? IconButton(
                          tooltip: 'Limpar busca',
                          onPressed: () {
                            _searchController.clear();
                            _viewModel.setSearchQuery('');
                          },
                          icon: const Icon(Icons.close_rounded),
                        )
                      : null,
                ),
                onChanged: _viewModel.setSearchQuery,
              ),
              const SizedBox(height: 12),

              // Chips de área
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: <Widget>[
                    ChoiceChip(
                      label: const Text('Todas'),
                      selected: _viewModel.selectedArea == null,
                      onSelected: (_) => _viewModel.selectArea(null),
                    ),
                    const SizedBox(width: 8),
                    for (final String area in _featuredAreas) ...<Widget>[
                      ChoiceChip(
                        key: Key('volunteer_area_$area'),
                        label: Text(SupportCatalog.areaLabel(area)),
                        selected: _viewModel.selectedArea == area,
                        onSelected: (_) => _viewModel.selectArea(area),
                      ),
                      const SizedBox(width: 8),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Filtros secundários (Município e Modalidade)
              Row(
                children: <Widget>[
                  Expanded(
                    child: DropdownButtonFormField<String?>(
                      key: const Key('volunteers_municipio_filter'),
                      initialValue: _viewModel.selectedMunicipio,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Município',
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                      ),
                      items: <DropdownMenuItem<String?>>[
                        const DropdownMenuItem<String?>(
                          value: null,
                          child: Text('Todos'),
                        ),
                        ..._viewModel.availableMunicipios.map(
                          (String m) => DropdownMenuItem<String?>(
                            value: m,
                            child: Text(m, overflow: TextOverflow.ellipsis),
                          ),
                        ),
                      ],
                      onChanged: _viewModel.selectMunicipio,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: DropdownButtonFormField<String?>(
                      key: const Key('volunteers_modalidade_filter'),
                      initialValue: _viewModel.selectedModalidade,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Atendimento',
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                      ),
                      items: <DropdownMenuItem<String?>>[
                        const DropdownMenuItem<String?>(
                          value: null,
                          child: Text('Todos'),
                        ),
                        ...SupportCatalog.modalidades.entries.map(
                          (MapEntry<String, String> entry) =>
                              DropdownMenuItem<String?>(
                            value: entry.key,
                            child: Text(
                              entry.value,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ],
                      onChanged: _viewModel.selectModalidade,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Text(
                    '${items.length} ${items.length == 1 ? 'profissional' : 'profissionais'}',
                    key: const Key('volunteers_filtered_count'),
                    style: text.titleSmall?.copyWith(
                      color: AppColors.roxoEscuro,
                    ),
                  ),
                  if (_viewModel.hasActiveFilters)
                    TextButton(
                      onPressed: () {
                        _searchController.clear();
                        _viewModel.clearFilters();
                      },
                      child: const Text('Limpar filtros'),
                    ),
                ],
              ),
              const SizedBox(height: 8),

              if (items.isEmpty)
                EmptyStateView(
                  icon: Icons.people_outline_rounded,
                  title: _viewModel.totalCount == 0
                      ? 'Ainda não há voluntárias publicadas.'
                      : 'Nenhuma profissional com esses filtros.',
                  message: _viewModel.totalCount == 0
                      ? 'Para orientação imediata e gratuita 24h, ligue 180.'
                      : 'Tente outra área ou forma de atendimento. Para orientação imediata, ligue 180.',
                  action: AppCoralButton(
                    label: 'Ligar para o 180',
                    icon: Icons.call_rounded,
                    onPressed: () => launcher.dialPhone('180'),
                  ),
                )
              else
                for (final ProfissionalModel v in items) ...<Widget>[
                  VolunteerCard(
                    volunteer: v,
                    onViewProfile: () => VolunteerDetailSheet.show(context, v),
                  ),
                  const SizedBox(height: 12),
                ],
            ],
          ),
        );
      },
    );
  }
}
