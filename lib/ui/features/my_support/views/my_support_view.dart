import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../data/models/meu_apoio_model.dart';
import '../../../../data/repositories/auth_repository.dart';
import '../../../../data/repositories/my_support_repository.dart';
import '../../../../data/repositories/session_repository.dart';
import '../../../../data/repositories/support_network_repository.dart';
import '../../../../data/services/api_exception.dart';
import '../../../../data/services/external_launcher_service.dart';
import '../../../../domain/constants/support_catalog.dart';
import '../../../../domain/models/support_result_item.dart';
import '../../../../domain/models/user_role.dart';
import '../../../../domain/models/user_session.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/empty_state_view.dart';
import '../../../core/widgets/status_banner.dart';
import '../../auth/widgets/change_password_dialog.dart';

/// Aba "Meu Apoio" (US-07.3 e US-07.5): exibe os serviços públicos e voluntárias
/// salvos pela conta autenticada, atualização de município e logout.
class MySupportView extends StatefulWidget {
  const MySupportView({super.key});

  @override
  State<MySupportView> createState() => _MySupportViewState();
}

class _MySupportViewState extends State<MySupportView> {
  Map<String, SupportResultItem> _catalogById = <String, SupportResultItem>{};
  String? _loadError;
  bool _loadingAll = false;
  bool _loadedForCurrentAuth = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bool isAuth = context.watch<SessionRepository>().isAuthenticated;
    if (isAuth && !_loadedForCurrentAuth) {
      _loadedForCurrentAuth = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _refresh());
    } else if (!isAuth && _loadedForCurrentAuth) {
      _loadedForCurrentAuth = false;
      _catalogById = <String, SupportResultItem>{};
      _loadError = null;
    }
  }

  Future<void> _refresh() async {
    if (!mounted) return;
    final SessionRepository session = context.read<SessionRepository>();
    if (!session.isAuthenticated) return;

    setState(() {
      _loadingAll = true;
      _loadError = null;
    });

    try {
      final SupportNetworkRepository networkRepo =
          context.read<SupportNetworkRepository>();
      final MySupportRepository mySupportRepo =
          context.read<MySupportRepository>();

      await Future.wait<void>(<Future<void>>[
        mySupportRepo.load(),
        networkRepo.fetchNetwork().then((SupportNetworkSnapshot snapshot) {
          final Map<String, SupportResultItem> mapped =
              <String, SupportResultItem>{};
          for (final item in snapshot.unidades.map(SupportResultItem.fromUnit)) {
            mapped[item.id] = item;
          }
          for (final item
              in snapshot.profissionais.map(SupportResultItem.fromVolunteer)) {
            mapped[item.id] = item;
          }
          _catalogById = mapped;
        }).catchError((_) {}),
      ]);
    } on ApiException catch (e) {
      if (!e.isUnauthorized) {
        _loadError = e.displayMessage;
      }
    } catch (_) {
      _loadError = 'Não foi possível carregar sua lista agora.';
    } finally {
      if (mounted) {
        setState(() => _loadingAll = false);
      }
    }
  }

  Future<void> _editMunicipio(UserAccount user) async {
    final List<String> cities =
        SupportCatalog.bairrosPorMunicipio.keys.toList()..sort();
    final String currentCity = (user.cidadeUf ?? '').split(',').first.trim();
    String? selected = cities.contains(currentCity) ? currentCity : null;

    final String? chosen = await showDialog<String?>(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: const Text('Atualizar município'),
              content: DropdownButtonFormField<String?>(
                initialValue: selected,
                decoration: const InputDecoration(labelText: 'Município (PE)'),
                items: <DropdownMenuItem<String?>>[
                  const DropdownMenuItem<String?>(
                    value: null,
                    child: Text('Prefiro não informar'),
                  ),
                  ...cities.map(
                    (String c) => DropdownMenuItem<String?>(
                      value: c,
                      child: Text(c),
                    ),
                  ),
                ],
                onChanged: (String? value) =>
                    setDialogState(() => selected = value),
              ),
              actions: <Widget>[
                TextButton(
                  onPressed: () => Navigator.of(context).pop('__cancel__'),
                  child: const Text('Cancelar'),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(selected ?? ''),
                  child: const Text('Salvar'),
                ),
              ],
            );
          },
        );
      },
    );

    if (chosen == null || chosen == '__cancel__' || !mounted) return;

    try {
      await context
          .read<AuthRepository>()
          .updateCidadeUf(chosen.isEmpty ? null : chosen);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Município atualizado.')),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.displayMessage)),
      );
    }
  }

  Future<void> _removeItem(MeuApoioItemModel item) async {
    try {
      await context.read<MySupportRepository>().removeByRecordId(item.id);
    } on ApiException catch (e) {
      if (!mounted || e.isUnauthorized) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.displayMessage)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final SessionRepository session = context.watch<SessionRepository>();
    final MySupportRepository mySupport = context.watch<MySupportRepository>();
    final TextTheme text = Theme.of(context).textTheme;

    if (!session.isAuthenticated) {
      return ListView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
        children: <Widget>[
          EmptyStateView(
            icon: Icons.favorite_outline_rounded,
            title: 'Guarde os contatos importantes em Meu apoio',
            message:
                'Criar conta é totalmente opcional. Com ela, você salva delegacias, '
                'centros de referência e voluntárias para acessar rapidamente quando precisar.',
            action: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                AppCoralButton(
                  key: const Key('my_support_login_btn'),
                  label: 'Entrar na minha conta',
                  fullWidth: true,
                  onPressed: () => context.push(
                    '${AppRoutes.login}?redirectTo=${Uri.encodeQueryComponent(AppRoutes.meuApoio)}',
                  ),
                ),
                const SizedBox(height: 10),
                AppOutlineButton(
                  key: const Key('my_support_register_btn'),
                  label: 'Criar conta gratuita',
                  fullWidth: true,
                  onPressed: () => context.push(
                    '${AppRoutes.cadastroUsuaria}?redirectTo=${Uri.encodeQueryComponent(AppRoutes.meuApoio)}',
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }

    final UserAccount user = session.currentUser!;
    final List<MeuApoioItemModel> savedItems = mySupport.items;

    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: <Widget>[
          // Cabeçalho da conta
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.lilasClaro,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: AppColors.roxoEscuro,
                      child: Text(
                        user.initials,
                        style: text.titleSmall?.copyWith(
                          color: AppColors.branco,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'Olá, ${user.firstName}',
                            style: text.titleLarge,
                          ),
                          Text(
                            user.cidadeUf?.isNotEmpty == true
                                ? user.cidadeUf!
                                : 'Município não informado',
                            style: text.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    TextButton.icon(
                      key: const Key('my_support_logout_btn'),
                      onPressed: () => context.read<AuthRepository>().logout(),
                      icon: const Icon(Icons.logout_rounded, size: 18),
                      label: const Text('Sair'),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    ActionChip(
                      avatar: const Icon(Icons.location_city_rounded, size: 16),
                      label: const Text('Alterar município'),
                      onPressed: () => _editMunicipio(user),
                    ),
                    ActionChip(
                      key: const Key('my_support_change_pw_chip'),
                      avatar: const Icon(Icons.lock_outline_rounded, size: 16),
                      label: const Text('Alterar senha'),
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
                    if (user.role == UserRole.voluntaria)
                      ActionChip(
                        avatar: const Icon(
                          Icons.volunteer_activism_outlined,
                          size: 16,
                        ),
                        label: const Text('Abrir painel da voluntária'),
                        onPressed: () =>
                            context.push(AppRoutes.painelVoluntaria),
                      ),
                    if (user.role == UserRole.admin)
                      ActionChip(
                        avatar: const Icon(
                          Icons.admin_panel_settings_outlined,
                          size: 16,
                        ),
                        label: const Text('Abrir painel admin'),
                        onPressed: () => context.push(AppRoutes.painelAdmin),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text('Itens salvos', style: text.titleLarge),
              Text(
                '${savedItems.length} ${savedItems.length == 1 ? 'item salvo' : 'itens salvos'}',
                key: const Key('my_support_count'),
                style: text.bodySmall?.copyWith(
                  color: AppColors.coralDark,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          if (_loadingAll && savedItems.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_loadError != null && savedItems.isEmpty)
            StatusBanner(
              type: StatusBannerType.error,
              title: 'Não foi possível carregar sua lista.',
              message: _loadError,
              action: AppOutlineButton(
                label: 'Tentar novamente',
                onPressed: _refresh,
              ),
            )
          else if (savedItems.isEmpty)
            EmptyStateView(
              icon: Icons.bookmark_border_rounded,
              title: 'Você ainda não salvou nada.',
              message:
                  'Ao buscar serviços ou voluntárias, toque em "Salvar em Meu apoio" para guardar aqui.',
              action: Wrap(
                spacing: 10,
                runSpacing: 10,
                alignment: WrapAlignment.center,
                children: <Widget>[
                  AppCoralButton(
                    label: 'Buscar apoio',
                    onPressed: () => context.push(AppRoutes.triagem),
                  ),
                  AppOutlineButton(
                    label: 'Ver mapa',
                    onPressed: () => context.go(AppRoutes.mapa),
                  ),
                ],
              ),
            )
          else
            for (final MeuApoioItemModel item in savedItems) ...<Widget>[
              _SavedSupportCard(
                item: item,
                resolved: _catalogById[item.targetId],
                busy: mySupport.isBusy(item.targetId),
                onRemove: () => _removeItem(item),
              ),
              const SizedBox(height: 12),
            ],
        ],
      ),
    );
  }
}

class _SavedSupportCard extends StatelessWidget {
  const _SavedSupportCard({
    required this.item,
    required this.resolved,
    required this.busy,
    required this.onRemove,
  });

  final MeuApoioItemModel item;
  final SupportResultItem? resolved;
  final bool busy;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final ExternalLauncherService launcher =
        context.read<ExternalLauncherService>();
    final String title = resolved?.nome ?? item.displayName;
    final String phone = resolved?.telefone ?? '';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: item.isUnit ? AppColors.lilasClaro : AppColors.coralSoft,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                item.isUnit ? 'Serviço público' : 'Voluntária',
                style: text.bodySmall?.copyWith(
                  color:
                      item.isUnit ? AppColors.roxoEscuro : AppColors.coralDark,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: text.titleMedium?.copyWith(color: AppColors.roxoEscuro),
            ),
            const SizedBox(height: 6),
            if (resolved != null) ...<Widget>[
              Text(resolved!.displayLocation, style: text.bodyMedium),
              if (resolved!.modalidades.isNotEmpty) ...<Widget>[
                const SizedBox(height: 4),
                Text(
                  resolved!.modalidades
                      .map(SupportCatalog.modalityLabel)
                      .join(' · '),
                  style: text.bodySmall?.copyWith(
                    color: AppColors.roxoEscuro,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ] else
              Text(
                'Este contato não está disponível no momento. Você pode removê-lo da sua lista.',
                style: text.bodyMedium?.copyWith(color: AppColors.alerta),
              ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                if (phone.isNotEmpty)
                  AppDarkButton(
                    label: phone,
                    icon: Icons.call_rounded,
                    onPressed: () => launcher.dialPhone(phone),
                  ),
                OutlinedButton.icon(
                  key: Key('remove_my_support_${item.id}'),
                  onPressed: busy ? null : onRemove,
                  icon: const Icon(Icons.delete_outline_rounded, size: 18),
                  label: const Text('Remover de Meu apoio'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
