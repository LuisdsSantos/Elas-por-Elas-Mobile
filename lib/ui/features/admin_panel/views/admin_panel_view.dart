import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../data/models/unidade_apoio_model.dart';
import '../../../../data/repositories/admin_units_repository.dart';
import '../../../../data/repositories/auth_repository.dart';
import '../../../../data/repositories/session_repository.dart';
import '../../../../domain/constants/support_catalog.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/empty_state_view.dart';
import '../../../core/widgets/error_retry_view.dart';
import '../../../core/widgets/status_banner.dart';
import '../view_models/admin_panel_view_model.dart';
import 'admin_unit_form_view.dart';

/// Painel Administrativo de Pontos de Apoio (`ROLE_ADMIN` — EP-09),
/// alinhado integralmente a `html/admin.html` e `js/admin.js` (08/12/2026).
class AdminPanelView extends StatefulWidget {
  const AdminPanelView({super.key});

  @override
  State<AdminPanelView> createState() => _AdminPanelViewState();
}

class _AdminPanelViewState extends State<AdminPanelView> {
  late final AdminPanelViewModel _viewModel;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _viewModel = AdminPanelViewModel(
      repository: context.read<AdminUnitsRepository>(),
    );
    _viewModel.loadAll();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _openUnitForm({UnidadeApoioModel? unit}) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (BuildContext context) => AdminUnitFormView(
          serviceTypes: _viewModel.serviceTypes,
          initialUnit: unit,
          onSubmit: (AdminUnitPayload payload) async {
            final UnidadeApoioModel? saved = unit == null
                ? await _viewModel.createUnit(payload)
                : await _viewModel.updateUnit(unit.id, payload);
            return saved != null
                ? null
                : (_viewModel.errorMessage ?? 'Não foi possível salvar.');
          },
        ),
      ),
    );
  }

  Future<void> _confirmDelete(UnidadeApoioModel unit) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Excluir ponto de apoio?'),
        content: Text(
          '"${unit.nome}" será removido permanentemente da busca e do mapa público.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            key: const Key('admin_confirm_delete'),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(
              'Excluir ponto',
              style: TextStyle(color: AppColors.erro),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    await _viewModel.deleteUnit(unit.id);
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final String adminName =
        context.watch<SessionRepository>().currentUser?.firstName ?? 'Admin';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Painel administrativo'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Abrir mapa público',
            onPressed: () => context.go(AppRoutes.mapa),
            icon: const Icon(Icons.map_outlined),
          ),
          IconButton(
            tooltip: 'Sair',
            onPressed: () async {
              await context.read<AuthRepository>().logout();
              if (context.mounted) {
                context.go(AppRoutes.inicio);
              }
            },
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('admin_new_unit_fab'),
        backgroundColor: AppColors.coralDark,
        foregroundColor: AppColors.branco,
        onPressed: () => _openUnitForm(),
        icon: const Icon(Icons.add_location_alt_outlined),
        label: const Text('Novo ponto'),
      ),
      body: ListenableBuilder(
        listenable: _viewModel,
        builder: (BuildContext context, _) {
          if (_viewModel.isLoading && _viewModel.allUnits.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (_viewModel.errorMessage != null && _viewModel.allUnits.isEmpty) {
            return ErrorRetryView(
              message: _viewModel.errorMessage!,
              onRetry: _viewModel.loadAll,
            );
          }

          final List<UnidadeApoioModel> items = _viewModel.filteredUnits;

          return RefreshIndicator(
            onRefresh: _viewModel.loadAll,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 96),
              children: <Widget>[
                Text('Olá, $adminName', style: text.headlineMedium),
                const SizedBox(height: 4),
                Text(
                  'Gerencie delegacias, centros de referência, defensorias e demais serviços exibidos na busca e no mapa.',
                  style: text.bodyMedium?.copyWith(color: AppColors.textoSuave),
                ),
                const SizedBox(height: 16),

                if (_viewModel.feedbackMessage != null) ...<Widget>[
                  StatusBanner(
                    key: const Key('admin_feedback_banner'),
                    type: StatusBannerType.success,
                    title: _viewModel.feedbackMessage!,
                    action: TextButton(
                      onPressed: () {
                        _viewModel.clearFeedback();
                        context.go(AppRoutes.mapa);
                      },
                      child: const Text('Abrir mapa público →'),
                    ),
                  ),
                  const SizedBox(height: 14),
                ],

                // 3 KPIs (US-09.1)
                Row(
                  children: <Widget>[
                    Expanded(
                      child: _AdminStatCard(
                        key: const Key('admin_stat_total'),
                        label: 'Cadastrados',
                        value: _viewModel.totalUnits.toString(),
                        color: AppColors.roxoEscuro,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _AdminStatCard(
                        key: const Key('admin_stat_map'),
                        label: 'No mapa',
                        value: _viewModel.unitsOnMapCount.toString(),
                        color: AppColors.sucesso,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _AdminStatCard(
                        key: const Key('admin_stat_cities'),
                        label: 'Municípios',
                        value: _viewModel.citiesCount.toString(),
                        color: AppColors.coralDark,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Busca e filtro por categoria (US-09.2)
                TextField(
                  key: const Key('admin_search_input'),
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Pesquisar por nome, bairro ou município',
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
                const SizedBox(height: 10),
                DropdownButtonFormField<String?>(
                  key: const Key('admin_category_filter'),
                  initialValue: _viewModel.selectedCategory,
                  decoration: const InputDecoration(
                    labelText: 'Filtrar por categoria',
                  ),
                  items: <DropdownMenuItem<String?>>[
                    const DropdownMenuItem<String?>(
                      value: null,
                      child: Text('Todas as categorias'),
                    ),
                    ...SupportCatalog.categoriasPosto.entries.map(
                      (MapEntry<String, String> entry) =>
                          DropdownMenuItem<String?>(
                        value: entry.key,
                        child: Text(entry.value),
                      ),
                    ),
                  ],
                  onChanged: _viewModel.selectCategory,
                ),
                const SizedBox(height: 16),

                if (items.isEmpty)
                  EmptyStateView(
                    icon: Icons.location_off_outlined,
                    title: _viewModel.allUnits.isEmpty
                        ? 'Nenhum ponto de apoio cadastrado.'
                        : 'Nenhum ponto encontrado com esse filtro.',
                    message: _viewModel.allUnits.isEmpty
                        ? 'Toque em "+ Novo ponto" para cadastrar a primeira unidade.'
                        : 'Tente limpar a busca ou escolher outra categoria.',
                    action: _viewModel.allUnits.isEmpty
                        ? AppCoralButton(
                            label: 'Cadastrar primeiro ponto',
                            onPressed: () => _openUnitForm(),
                          )
                        : null,
                  )
                else
                  for (final UnidadeApoioModel u in items) ...<Widget>[
                    _AdminUnitCard(
                      unit: u,
                      busy: _viewModel.isMutating,
                      onEdit: () => _openUnitForm(unit: u),
                      onDelete: () => _confirmDelete(u),
                    ),
                    const SizedBox(height: 12),
                  ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _AdminStatCard extends StatelessWidget {
  const _AdminStatCard({
    super.key,
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    return MergeSemantics(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                value,
                style: text.headlineMedium?.copyWith(color: color),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: text.bodySmall,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AdminUnitCard extends StatelessWidget {
  const _AdminUnitCard({
    required this.unit,
    required this.busy,
    required this.onEdit,
    required this.onDelete,
  });

  final UnidadeApoioModel unit;
  final bool busy;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final String category = unit.resolvedCategory;
    final Color catColor = AppColors.colorForUnitCategory(category);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Wrap(
              spacing: 8,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: catColor.withAlpha(28),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    SupportCatalog.unitCategoryLabel(category),
                    style: text.bodySmall?.copyWith(
                      color: catColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: unit.hasCoordinates
                        ? AppColors.sucessoFundo
                        : AppColors.alertaFundo,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    unit.hasCoordinates
                        ? 'No mapa (${unit.latitude!.toStringAsFixed(4)}, ${unit.longitude!.toStringAsFixed(4)})'
                        : 'Sem coordenadas no mapa',
                    style: text.bodySmall?.copyWith(
                      color: unit.hasCoordinates
                          ? AppColors.sucesso
                          : AppColors.alerta,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              unit.nome,
              style: text.titleMedium?.copyWith(color: AppColors.roxoEscuro),
            ),
            const SizedBox(height: 4),
            Text(
              '${unit.endereco ?? 'Endereço não informado'}'
              '${unit.bairro != null && unit.bairro!.isNotEmpty ? ' · ${unit.bairro}' : ''}'
              ' · ${unit.cidade}',
              style: text.bodyMedium,
            ),
            const SizedBox(height: 2),
            Text(
              '${unit.telefone != null && unit.telefone!.isNotEmpty ? 'Tel.: ${unit.telefone} · ' : ''}'
              '${unit.horarioFuncionamento ?? 'Horário não informado'}',
              style: text.bodySmall,
            ),
            if (unit.servicos.isNotEmpty) ...<Widget>[
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: unit.servicos
                    .map<Widget>(
                      (s) => Chip(
                        label: Text(s.nome),
                        visualDensity: VisualDensity.compact,
                      ),
                    )
                    .toList(),
              ),
            ],
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              children: <Widget>[
                AppOutlineButton(
                  key: Key('admin_edit_${unit.id}'),
                  label: 'Editar',
                  icon: Icons.edit_outlined,
                  onPressed: busy ? null : onEdit,
                ),
                OutlinedButton.icon(
                  key: Key('admin_delete_${unit.id}'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.erro,
                    side: const BorderSide(color: AppColors.erro),
                  ),
                  onPressed: busy ? null : onDelete,
                  icon: const Icon(Icons.delete_outline_rounded, size: 18),
                  label: const Text('Excluir'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
