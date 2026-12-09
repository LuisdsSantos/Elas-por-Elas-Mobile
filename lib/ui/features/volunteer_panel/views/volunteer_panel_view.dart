import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../data/models/community_models.dart';
import '../../../../data/models/profissional_model.dart';
import '../../../../data/models/tipo_servico_model.dart';
import '../../../../data/repositories/auth_repository.dart';
import '../../../../data/repositories/community_repository.dart';
import '../../../../data/repositories/volunteer_profile_repository.dart';
import '../../../../domain/constants/support_catalog.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/error_retry_view.dart';
import '../../../core/widgets/quick_exit_button.dart';
import '../../../core/widgets/status_banner.dart';
import '../../auth/auth_validators.dart';
import '../../auth/widgets/change_password_dialog.dart';
import '../../volunteers/widgets/volunteer_card.dart';
import '../data/volunteer_guides.dart';
import '../view_models/volunteer_panel_view_model.dart';

/// Painel completo da Profissional Voluntária (EP-08: Início, Perfil, Materiais e Conta).
class VolunteerPanelView extends StatefulWidget {
  const VolunteerPanelView({super.key});

  @override
  State<VolunteerPanelView> createState() => _VolunteerPanelViewState();
}

class _VolunteerPanelViewState extends State<VolunteerPanelView> {
  late final VolunteerPanelViewModel _viewModel;

  // Controladores do formulário de edição (aba Perfil)
  final TextEditingController _profissaoController = TextEditingController();
  final TextEditingController _registroController = TextEditingController();
  final TextEditingController _bioController = TextEditingController();
  final TextEditingController _dispController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _bairroController = TextEditingController();
  final TextEditingController _enderecoController = TextEditingController();
  final TextEditingController _modReplyController = TextEditingController();

  String _selectedArea = 'PSICOLOGIA';
  String _selectedMunicipio = 'Recife';
  String _selectedModRoom = 'acolhimento';
  Set<String> _selectedServices = <String>{};
  Set<String> _selectedModes = <String>{};
  bool _formHydrated = false;

  static const Map<String, String> _modRooms = <String, String>{
    'acolhimento': 'Acolhimento',
    'recomecos': 'Recomeços',
    'maternidade': 'Mães',
    'autoestima': 'Autoestima',
  };

  static const List<String> _modTemplates = <String>[
    'Lembrando os combinados: não compartilhe telefone, e-mail ou endereço na roda.',
    'Estamos aqui acompanhando. Se precisar de apoio imediato, ligue 180 ou 190.',
    'Obrigada pelo acolhimento de todas nesta conversa 💜',
  ];

  @override
  void initState() {
    super.initState();
    _viewModel = VolunteerPanelViewModel(
      profileRepository: context.read<VolunteerProfileRepository>(),
      authRepository: context.read<AuthRepository>(),
      communityRepository: context.read<CommunityRepository>(),
    );
    _viewModel.addListener(_hydrateFormWhenLoaded);
    _viewModel.loadProfile();
  }

  void _hydrateFormWhenLoaded() {
    final ProfissionalModel? p = _viewModel.profile;
    if (p == null || _formHydrated) return;
    _formHydrated = true;
    _selectedArea = SupportCatalog.areasVoluntaria.containsKey(p.area)
        ? p.area!
        : 'PSICOLOGIA';
    _profissaoController.text =
        p.profissao ?? SupportCatalog.areaLabel(_selectedArea);
    _registroController.text = p.registroProfissional ?? '';
    _bioController.text = p.biografia ?? '';
    _dispController.text = p.disponibilidade ?? '';
    _phoneController.text = p.telefone ?? '';
    final String city = p.municipio;
    _selectedMunicipio = SupportCatalog.bairrosPorMunicipio.containsKey(city)
        ? city
        : 'Recife';
    _bairroController.text = p.bairro ?? '';
    _enderecoController.text = p.endereco ?? '';
    _selectedServices = p.servicos.map((s) => s.codigo).toSet();
    _selectedModes = p.modalidades.toSet();
  }

  @override
  void dispose() {
    _viewModel.removeListener(_hydrateFormWhenLoaded);
    _viewModel.dispose();
    _profissaoController.dispose();
    _registroController.dispose();
    _bioController.dispose();
    _dispController.dispose();
    _phoneController.dispose();
    _bairroController.dispose();
    _enderecoController.dispose();
    _modReplyController.dispose();
    super.dispose();
  }

  ProfissionalModel _buildPreviewModel(ProfissionalModel base) {
    return ProfissionalModel(
      id: base.id,
      tipoServicoId: base.tipoServicoId,
      tipoServico: base.tipoServico,
      nome: base.nome,
      telefone: _phoneController.text.trim(),
      area: _selectedArea,
      profissao: _profissaoController.text.trim().isNotEmpty
          ? _profissaoController.text.trim()
          : SupportCatalog.areaLabel(_selectedArea),
      registroProfissional: _registroController.text.trim(),
      biografia: _bioController.text.trim().isNotEmpty
          ? _bioController.text.trim()
          : 'Escreva uma apresentação curta e acolhedora.',
      cidadeUf: '$_selectedMunicipio, PE',
      bairro: _bairroController.text.trim(),
      endereco: _selectedModes.contains('PRESENCIAL')
          ? _enderecoController.text.trim()
          : null,
      modalidades: _selectedModes.toList(),
      disponibilidade: _dispController.text.trim().isNotEmpty
          ? _dispController.text.trim()
          : 'Dias e horários',
      servicos: _selectedServices
          .map<TipoServicoModel>(
            (String c) => TipoServicoModel(
              id: c,
              codigo: c,
              nome: SupportCatalog.serviceLabel(c),
            ),
          )
          .toList(),
      status: base.status,
      ativa: base.ativa,
      verificadoEm: base.verificadoEm,
      criadoEm: base.criadoEm,
      unidades: base.unidades,
    );
  }

  Future<void> _saveProfile() async {
    final bool ok = await _viewModel.saveProfile(
      VolunteerProfileUpdatePayload(
        area: _selectedArea,
        profissao: _profissaoController.text.trim().isEmpty
            ? null
            : _profissaoController.text.trim(),
        registroProfissional: _registroController.text.trim().isEmpty
            ? null
            : _registroController.text.trim(),
        biografia: _bioController.text.trim().isEmpty
            ? null
            : _bioController.text.trim(),
        cidadeUf: '$_selectedMunicipio, PE',
        bairro: _bairroController.text.trim().isEmpty
            ? null
            : _bairroController.text.trim(),
        endereco: _selectedModes.contains('PRESENCIAL') &&
                _enderecoController.text.trim().isNotEmpty
            ? _enderecoController.text.trim()
            : null,
        telefone: _phoneController.text.trim().isEmpty
            ? null
            : _phoneController.text.trim(),
        modalidades: _selectedModes.toList(),
        disponibilidade: _dispController.text.trim().isEmpty
            ? null
            : _dispController.text.trim(),
        servicoCodigos: _selectedServices.toList(),
      ),
    );
    if (ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Alterações do perfil salvas!')),
      );
    }
  }

  Future<void> _confirmDeactivate() async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Desativar seu perfil?'),
        content: const Text(
          'Seu perfil sai da rede na hora e você será desconectada. '
          'Para reativá-lo depois, fale com a equipe.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            key: const Key('vol_confirm_deactivate'),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(
              'Desativar perfil',
              style: TextStyle(color: AppColors.erro),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    final bool ok = await _viewModel.deactivateAccount();
    if (ok && mounted) {
      context.go(AppRoutes.inicio);
    }
  }

  void _openGuideSheet(VolunteerGuide guide) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColors.branco,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (BuildContext context) {
        final TextTheme text = Theme.of(context).textTheme;
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Container(
                      width: 6,
                      height: 28,
                      decoration: BoxDecoration(
                        color: guide.color,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(child: Text(guide.title, style: text.titleLarge)),
                    IconButton(
                      tooltip: 'Fechar guia',
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                for (final String b in guide.bullets) ...<Widget>[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Padding(
                        padding: const EdgeInsets.only(top: 7),
                        child: Icon(Icons.circle, size: 7, color: guide.color),
                      ),
                      const SizedBox(width: 10),
                      Expanded(child: Text(b, style: text.bodyLarge)),
                    ],
                  ),
                  const SizedBox(height: 8),
                ],
                if (guide.footerNote != null) ...<Widget>[
                  const SizedBox(height: 6),
                  StatusBanner(
                    type: StatusBannerType.info,
                    title: guide.footerNote!,
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 5,
      child: ListenableBuilder(
        listenable: _viewModel,
        builder: (BuildContext context, _) {
          final int pendingModCount =
              (_viewModel.moderation?.pendingReportsCount ?? 0) +
                  (_viewModel.moderation?.riskAlerts.length ?? 0);

          return Scaffold(
            appBar: AppBar(
              title: const Text('Painel da voluntária'),
              actions: const <Widget>[
                Padding(
                  padding: EdgeInsets.only(right: 12),
                  child: QuickExitButton(compact: true),
                ),
              ],
              bottom: TabBar(
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                tabs: <Widget>[
                  const Tab(text: 'Início'),
                  const Tab(text: 'Perfil'),
                  Tab(
                    key: const Key('vol_tab_moderation'),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        const Text('Moderação'),
                        if (pendingModCount > 0) ...<Widget>[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.coralDark,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              '$pendingModCount',
                              style: const TextStyle(
                                color: AppColors.branco,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const Tab(text: 'Materiais'),
                  const Tab(text: 'Conta'),
                ],
              ),
            ),
            body: _buildBody(context),
          );
        },
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (_viewModel.isLoading && _viewModel.profile == null) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_viewModel.profile == null) {
      return ErrorRetryView(
        message:
            _viewModel.errorMessage ?? 'Não foi possível carregar o painel.',
        onRetry: _viewModel.loadProfile,
      );
    }

    final ProfissionalModel profile = _viewModel.profile!;

    return TabBarView(
      children: <Widget>[
        _buildDashboardTab(context, profile),
        _buildEditProfileTab(context, profile),
        _buildModerationTab(context),
        _buildGuidesTab(context),
        _buildAccountTab(context),
      ],
    );
  }

  Widget _buildDashboardTab(BuildContext context, ProfissionalModel profile) {
    final TextTheme text = Theme.of(context).textTheme;
    final int pct = _viewModel.completionPercent;

    return RefreshIndicator(
      onRefresh: _viewModel.loadProfile,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        children: <Widget>[
          Text(
            'Olá, ${profile.nome.split(' ').first}!',
            style: text.headlineMedium,
          ),
          const SizedBox(height: 12),
          if (profile.isApproved)
            StatusBanner(
              key: const Key('vol_status_approved'),
              type: StatusBannerType.success,
              title: 'Perfil verificado e publicado.',
              message:
                  'Registro ${profile.registroProfissional ?? ''} verificado em ${SupportCatalog.formatDateBr(profile.verificadoEm)}.',
            )
          else
            const StatusBanner(
              key: Key('vol_status_pending'),
              type: StatusBannerType.warning,
              title: 'Seu cadastro está em análise.',
              message:
                  'A equipe está verificando seu registro profissional. Enquanto isso, complete seu perfil — ele aparece para as mulheres após a aprovação.',
            ),
          const SizedBox(height: 16),

          // Switch de disponibilidade (US-08.3)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  SwitchListTile.adaptive(
                    key: const Key('vol_availability_switch'),
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      profile.ativa ? 'Aceitando novos contatos' : 'Em pausa',
                      style: text.titleMedium?.copyWith(
                        color: AppColors.roxoEscuro,
                      ),
                    ),
                    subtitle: Text(
                      profile.ativa
                          ? 'Seu perfil aparece na busca e na rede de voluntárias.'
                          : 'Seu perfil não aparece na busca enquanto estiver em pausa.',
                    ),
                    value: profile.ativa,
                    onChanged: _viewModel.isTogglingAvailability
                        ? null
                        : (bool value) => _viewModel.toggleAvailability(value),
                  ),
                  if (_viewModel.availabilityError != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        _viewModel.availabilityError!,
                        style: text.bodySmall?.copyWith(color: AppColors.erro),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Checklist de completude (US-08.2)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Text(
                        'Completude do perfil',
                        style: text.titleMedium?.copyWith(
                          color: AppColors.roxoEscuro,
                        ),
                      ),
                      Text(
                        pct == 100 ? 'Perfil completo!' : '$pct% preenchido',
                        key: const Key('vol_progress_label'),
                        style: text.labelMedium?.copyWith(
                          color: pct == 100
                              ? AppColors.sucesso
                              : AppColors.coralDark,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: pct / 100.0,
                      minHeight: 8,
                      semanticsLabel: 'Completude do perfil',
                      backgroundColor: AppColors.lilasClaro,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        pct == 100 ? AppColors.sucesso : AppColors.roxoEscuro,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  for (final ProfileChecklistItem item
                      in _viewModel.checklist) ...<Widget>[
                    Semantics(
                      label:
                          '${item.label}, ${item.completed ? 'concluído' : 'pendente'}',
                      excludeSemantics: true,
                      child: Row(
                        children: <Widget>[
                          Icon(
                            item.completed
                                ? Icons.check_circle_rounded
                                : Icons.radio_button_unchecked_rounded,
                            size: 18,
                            color: item.completed
                                ? AppColors.sucesso
                                : AppColors.cinzaLinha,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              item.label,
                              style: text.bodyMedium?.copyWith(
                                color: item.completed
                                    ? AppColors.textoSuave
                                    : AppColors.texto,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 6),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Resumo de moderação e próximo turno (US-10.4)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Moderação das Rodas',
                    style: text.titleMedium?.copyWith(
                      color: AppColors.roxoEscuro,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _viewModel.moderation?.nextShift != null
                        ? 'Seu próximo turno: ${_viewModel.moderation!.nextShift!.dayOfWeek}, ${_viewModel.moderation!.nextShift!.timeSlot}.'
                        : 'Você ainda não tem turno agendado nesta semana.',
                    style: text.bodyMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${_viewModel.moderation?.pendingReportsCount ?? 0} denúncias pendentes · ${_viewModel.moderation?.riskAlerts.length ?? 0} alertas ativos',
                    style: text.bodySmall?.copyWith(
                      color: AppColors.coralDark,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEditProfileTab(BuildContext context, ProfissionalModel profile) {
    final TextTheme text = Theme.of(context).textTheme;
    final List<String> cities =
        SupportCatalog.bairrosPorMunicipio.keys.toList()..sort();
    final List<MapEntry<String, String>> editableServices = SupportCatalog
        .tiposServico.entries
        .where((MapEntry<String, String> e) => e.key != 'DELEGACIA')
        .toList();
    final bool isPresencial = _selectedModes.contains('PRESENCIAL');

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      children: <Widget>[
        Text('Prévia do seu card', style: text.titleMedium),
        const SizedBox(height: 8),
        if (!profile.ativa) ...<Widget>[
          const StatusBanner(
            type: StatusBannerType.warning,
            title: 'Em pausa: este card não aparece na busca agora.',
          ),
          const SizedBox(height: 8),
        ],
        Semantics(
          label: 'Prévia visual do seu cartão na rede de voluntárias',
          excludeSemantics: true,
          child: AbsorbPointer(
            child: VolunteerCard(
              volunteer: _buildPreviewModel(profile),
              showSaveButton: false,
              onViewProfile: () {},
            ),
          ),
        ),
        const SizedBox(height: 20),

        Text('Dados profissionais', style: text.titleMedium),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          initialValue: _selectedArea,
          decoration: const InputDecoration(labelText: 'Área de atuação'),
          items: SupportCatalog.areasVoluntaria.entries
              .map<DropdownMenuItem<String>>(
                (MapEntry<String, String> e) => DropdownMenuItem<String>(
                  value: e.key,
                  child: Text(e.value),
                ),
              )
              .toList(),
          onChanged: (String? value) {
            if (value != null) setState(() => _selectedArea = value);
          },
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _profissaoController,
          decoration: const InputDecoration(
            labelText: 'Profissão',
            hintText: 'Ex.: Psicóloga, Advogada, Assistente Social',
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _registroController,
          decoration: const InputDecoration(
            labelText: 'Registro profissional',
            hintText: 'Ex.: CRP 02/12345',
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 12),
        TextField(
          key: const Key('vol_edit_bio'),
          controller: _bioController,
          maxLines: 4,
          decoration: InputDecoration(
            labelText: 'Apresentação (mín. 60 caracteres para perfil completo)',
            helperText: '${_bioController.text.trim().length} caracteres',
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 16),

        Text('Como você pode ajudar', style: text.titleSmall),
        const SizedBox(height: 6),
        for (final MapEntry<String, String> srv in editableServices)
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(srv.value),
            value: _selectedServices.contains(srv.key),
            onChanged: (bool? checked) {
              setState(() {
                if (checked == true) {
                  _selectedServices.add(srv.key);
                } else {
                  _selectedServices.remove(srv.key);
                }
              });
            },
          ),
        const SizedBox(height: 12),

        Text('Formas de atendimento', style: text.titleSmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: SupportCatalog.modalidades.entries
              .map<Widget>(
                (MapEntry<String, String> entry) => FilterChip(
                  label: Text(entry.value),
                  selected: _selectedModes.contains(entry.key),
                  onSelected: (bool selected) {
                    setState(() {
                      if (selected) {
                        _selectedModes.add(entry.key);
                      } else {
                        _selectedModes.remove(entry.key);
                      }
                    });
                  },
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _dispController,
          decoration: const InputDecoration(
            labelText: 'Dias e horários de atendimento',
            hintText: 'Ex.: Seg e Qua, 18h às 20h',
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _phoneController,
          keyboardType: TextInputType.phone,
          inputFormatters: <TextInputFormatter>[BrPhoneInputFormatter()],
          decoration: const InputDecoration(
            labelText: 'Telefone de contato',
            hintText: '(81) 90000-0000',
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          initialValue: _selectedMunicipio,
          decoration: const InputDecoration(labelText: 'Município'),
          items: cities
              .map<DropdownMenuItem<String>>(
                (String city) => DropdownMenuItem<String>(
                  value: city,
                  child: Text(city),
                ),
              )
              .toList(),
          onChanged: (String? value) {
            if (value != null) setState(() => _selectedMunicipio = value);
          },
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _bairroController,
          decoration: const InputDecoration(
            labelText: 'Bairro',
            hintText: 'Ex.: Boa Viagem',
          ),
          onChanged: (_) => setState(() {}),
        ),
        if (isPresencial) ...<Widget>[
          const SizedBox(height: 12),
          TextField(
            controller: _enderecoController,
            decoration: const InputDecoration(
              labelText: 'Endereço do atendimento presencial (opcional)',
              hintText: 'Ou informe "Endereço informado no contato"',
            ),
            onChanged: (_) => setState(() {}),
          ),
        ],
        const SizedBox(height: 18),
        if (_viewModel.errorMessage != null) ...<Widget>[
          StatusBanner(
            type: StatusBannerType.error,
            title: _viewModel.errorMessage!,
          ),
          const SizedBox(height: 12),
        ],
        AppCoralButton(
          key: const Key('vol_save_profile_btn'),
          label: 'Salvar alterações',
          isLoading: _viewModel.isSaving,
          fullWidth: true,
          onPressed: _saveProfile,
        ),
      ],
    );
  }

  Widget _buildModerationTab(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final ModerationDashboardModel? mod = _viewModel.moderation;

    return RefreshIndicator(
      onRefresh: _viewModel.loadModeration,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        children: <Widget>[
          Text('Moderação das Rodas', style: text.titleLarge),
          const SizedBox(height: 4),
          Text(
            'Acompanhe alertas de risco, revise denúncias e organize sua escala de turnos semanais.',
            style: text.bodyMedium?.copyWith(color: AppColors.textoSuave),
          ),
          const SizedBox(height: 14),

          if (_viewModel.moderationError != null) ...<Widget>[
            StatusBanner(
              key: const Key('vol_mod_error_banner'),
              type: StatusBannerType.error,
              title: 'Moderação indisponível',
              message: _viewModel.moderationError,
              action: TextButton(
                onPressed: _viewModel.loadModeration,
                child: const Text('Tentar novamente'),
              ),
            ),
            const SizedBox(height: 14),
          ],

          if (_viewModel.moderationFeedback != null) ...<Widget>[
            StatusBanner(
              type: StatusBannerType.success,
              title: _viewModel.moderationFeedback!,
            ),
            const SizedBox(height: 14),
          ],

          // Alertas de risco ativos (US-10.3)
          if (mod != null && mod.riskAlerts.isNotEmpty) ...<Widget>[
            for (final ModerationRiskAlertModel alert
                in mod.riskAlerts) ...<Widget>[
              StatusBanner(
                key: Key('vol_risk_alert_${alert.messageId}'),
                type: StatusBannerType.error,
                title:
                    'Alerta de risco · ${alert.roomName} · ${alert.formattedTime}',
                message: alert.text,
                action: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    AppDarkButton(
                      label: 'Abrir roda',
                      onPressed: () => context.push(AppRoutes.rodaDeConversa),
                    ),
                    AppOutlineButton(
                      label: 'Marcar como acompanhado',
                      onPressed: _viewModel.isModerating
                          ? null
                          : () => _viewModel
                              .acknowledgeRiskAlert(alert.messageId),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],
          ],

          // Resposta rápida como Moderação (US-10.3)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Responder como Moderação',
                    style: text.titleMedium?.copyWith(
                      color: AppColors.roxoEscuro,
                    ),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: _selectedModRoom,
                    decoration: const InputDecoration(labelText: 'Roda alvo'),
                    items: _modRooms.entries
                        .map<DropdownMenuItem<String>>(
                          (MapEntry<String, String> e) =>
                              DropdownMenuItem<String>(
                            value: e.key,
                            child: Text(e.value),
                          ),
                        )
                        .toList(),
                    onChanged: (String? v) {
                      if (v != null) setState(() => _selectedModRoom = v);
                    },
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: _modTemplates
                        .map<Widget>(
                          (String tpl) => ActionChip(
                            label: Text(
                              tpl,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            onPressed: () => _modReplyController.text = tpl,
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    key: const Key('vol_mod_reply_input'),
                    controller: _modReplyController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      hintText: 'Mensagem oficial da Moderação...',
                    ),
                  ),
                  const SizedBox(height: 10),
                  AppPrimaryButton(
                    key: const Key('vol_mod_reply_submit'),
                    label: 'Publicar na roda',
                    isLoading: _viewModel.isModerating,
                    onPressed: () async {
                      final bool ok = await _viewModel.replyAsModeration(
                        roomSlug: _selectedModRoom,
                        text: _modReplyController.text,
                      );
                      if (ok) _modReplyController.clear();
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),

          // Fila de denúncias (US-10.3)
          Text(
            'Fila de denúncias (${mod?.pendingReportsCount ?? 0} pendentes)',
            style: text.titleMedium?.copyWith(color: AppColors.roxoEscuro),
          ),
          const SizedBox(height: 10),
          if (mod == null || mod.reports.isEmpty)
            const StatusBanner(
              type: StatusBannerType.info,
              title: 'Nenhuma denúncia para revisar 💜',
            )
          else
            for (final ModerationReportModel report in mod.reports) ...<Widget>[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        '${report.reason} · Roda ${report.roomName} · ${report.nickname} · ${report.formattedTime}',
                        style: text.bodySmall?.copyWith(
                          color: AppColors.coralDark,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text('“${report.text}”', style: text.bodyMedium),
                      const SizedBox(height: 10),
                      if (!report.isPending)
                        Text(
                          report.decisionLabel,
                          style: text.bodySmall?.copyWith(
                            color: AppColors.sucesso,
                            fontWeight: FontWeight.w700,
                          ),
                        )
                      else
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: <Widget>[
                            AppCoralButton(
                              key: Key('vol_report_remove_${report.id}'),
                              label: 'Remover',
                              onPressed: _viewModel.isModerating
                                  ? null
                                  : () => _viewModel.decideReport(
                                        report.id,
                                        'REMOVER',
                                      ),
                            ),
                            AppOutlineButton(
                              label: 'Remover e pausar 24h',
                              onPressed: _viewModel.isModerating
                                  ? null
                                  : () => _viewModel.decideReport(
                                        report.id,
                                        'BLOQUEAR',
                                      ),
                            ),
                            TextButton(
                              onPressed: _viewModel.isModerating
                                  ? null
                                  : () => _viewModel.decideReport(
                                        report.id,
                                        'MANTER',
                                      ),
                              child: const Text('Manter'),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],
          const SizedBox(height: 18),

          // Escala de turnos semanais (US-10.4)
          Text(
            'Escala semanal de turnos',
            style: text.titleMedium?.copyWith(color: AppColors.roxoEscuro),
          ),
          const SizedBox(height: 4),
          Text(
            mod?.nextShift != null
                ? 'Seu próximo turno: ${mod!.nextShift!.dayOfWeek}, ${mod.nextShift!.timeSlot}.'
                : 'Você ainda não assumiu nenhum turno nesta semana.',
            key: const Key('vol_next_shift_label'),
            style: text.bodySmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          if (mod != null)
            for (final ModerationShiftModel shift in mod.shifts) ...<Widget>[
              Card(
                color: shift.isMine ? AppColors.lilasClaro : null,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              '${shift.dayOfWeek} · ${shift.timeSlot}',
                              style: text.titleSmall?.copyWith(
                                color: AppColors.roxoEscuro,
                              ),
                            ),
                            Text(
                              '${shift.occupied}/${shift.capacity} moderadoras',
                              style: text.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      OutlinedButton(
                        key: Key('vol_shift_btn_${shift.id}'),
                        onPressed: (shift.isFull || _viewModel.isModerating)
                            ? null
                            : () => _viewModel.toggleShift(shift.id),
                        child: Text(
                          shift.isMine
                              ? 'Sair do turno'
                              : shift.isFull
                                  ? 'Completo'
                                  : 'Assumir turno',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
            ],
        ],
      ),
    );
  }

  Widget _buildGuidesTab(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      children: <Widget>[
        Text('Materiais e guias', style: text.titleLarge),
        const SizedBox(height: 4),
        Text(
          'Disponíveis 100% offline para consulta rápida.',
          style: text.bodyMedium?.copyWith(color: AppColors.textoSuave),
        ),
        const SizedBox(height: 14),
        for (final VolunteerGuide guide
            in VolunteerGuidesCatalog.all) ...<Widget>[
          Card(
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => _openGuideSheet(guide),
              child: Container(
                decoration: BoxDecoration(
                  border: Border(left: BorderSide(color: guide.color, width: 6)),
                ),
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            guide.title,
                            style: text.titleMedium?.copyWith(
                              color: AppColors.roxoEscuro,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(guide.summary, style: text.bodyMedium),
                        ],
                      ),
                    ),
                    Icon(Icons.arrow_forward_rounded, color: guide.color),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }

  Widget _buildAccountTab(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      children: <Widget>[
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Segurança da conta',
                  style: text.titleMedium?.copyWith(
                    color: AppColors.roxoEscuro,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Altere sua senha regularmente para manter seu acesso protegido.',
                  style: text.bodyMedium,
                ),
                const SizedBox(height: 12),
                AppOutlineButton(
                  key: const Key('vol_change_password_btn'),
                  label: 'Alterar senha',
                  icon: Icons.lock_outline_rounded,
                  fullWidth: true,
                  onPressed: () async {
                    final bool? changed =
                        await ChangePasswordDialog.show(context);
                    if (changed == true && context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Senha atualizada com sucesso.'),
                        ),
                      );
                    }
                  },
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        AppOutlineButton(
          label: 'Sair da conta',
          icon: Icons.logout_rounded,
          fullWidth: true,
          onPressed: () async {
            await context.read<AuthRepository>().logout();
            if (context.mounted) {
              context.go(AppRoutes.inicio);
            }
          },
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.erroFundo,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.erro.withAlpha(80)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Desativar perfil profissional',
                style: text.titleMedium?.copyWith(color: AppColors.erro),
              ),
              const SizedBox(height: 6),
              Text(
                'Seu perfil deixa de aparecer na busca imediatamente e sua sessão é encerrada.',
                style: text.bodyMedium,
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                key: const Key('vol_deactivate_btn'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.erro,
                  side: const BorderSide(color: AppColors.erro),
                ),
                onPressed: _confirmDeactivate,
                icon: const Icon(Icons.delete_forever_outlined),
                label: const Text('Desativar meu perfil'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
