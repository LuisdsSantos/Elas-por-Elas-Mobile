import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../data/models/community_models.dart';
import '../../../../data/repositories/community_repository.dart';
import '../../../../data/services/external_launcher_service.dart';
import '../../../../domain/services/community_safety_guard.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/error_retry_view.dart';
import '../../../core/widgets/quick_exit_button.dart';
import '../../../core/widgets/status_banner.dart';
import '../view_models/community_view_model.dart';

/// Roda de Conversa Anônima e Segura (EP-10: US-10.1 e US-10.2).
class CommunityView extends StatefulWidget {
  const CommunityView({super.key});

  @override
  State<CommunityView> createState() => _CommunityViewState();
}

class _CommunityViewState extends State<CommunityView> {
  late final CommunityViewModel _viewModel;
  final TextEditingController _nickController = TextEditingController();
  final TextEditingController _msgController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  String? _joinError;

  @override
  void initState() {
    super.initState();
    _viewModel = CommunityViewModel(
      repository: context.read<CommunityRepository>(),
    );
  }

  @override
  void dispose() {
    _nickController.dispose();
    _msgController.dispose();
    _scrollController.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _submitJoin() async {
    final String? error = await _viewModel.join(
      rawNickname: _nickController.text,
      acceptedRules: _viewModel.rulesAccepted,
    );
    if (!mounted) return;
    setState(() => _joinError = error);
    if (error == null) {
      _scrollToBottom();
    }
  }

  Future<void> _sendMessage([String? presetText]) async {
    final String text = presetText ?? _msgController.text;
    final bool sent = await _viewModel.sendMessage(text);
    if (sent && presetText == null) {
      _msgController.clear();
    }
    if (sent) {
      _scrollToBottom();
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _showRulesDialog() {
    showDialog<void>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: const Text('Combinados da Roda'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              for (final String rule in CommunitySafetyGuard.rules) ...<Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Text(
                      '• ',
                      style: TextStyle(
                        color: AppColors.roxoEscuro,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Expanded(child: Text(rule)),
                  ],
                ),
                const SizedBox(height: 8),
              ],
            ],
          ),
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

  Future<void> _showReportDialog(CommunityMessageModel message) async {
    String selectedReason = CommunitySafetyGuard.reportReasons.first;
    final String? confirmedReason = await showDialog<String>(
      context: context,
      builder: (BuildContext context) => StatefulBuilder(
        builder: (BuildContext context, StateSetter setDialogState) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(22),
            ),
            title: const Text('Denunciar mensagem'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Text(
                    'A mensagem será ocultada para você imediatamente e enviada para revisão da moderação.',
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: selectedReason,
                    decoration: const InputDecoration(labelText: 'Motivo'),
                    items: CommunitySafetyGuard.reportReasons
                        .map<DropdownMenuItem<String>>(
                          (String r) => DropdownMenuItem<String>(
                            value: r,
                            child: Text(r),
                          ),
                        )
                        .toList(),
                    onChanged: (String? v) {
                      if (v != null) setDialogState(() => selectedReason = v);
                    },
                  ),
                ],
              ),
            ),
            actions: <Widget>[
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancelar'),
              ),
              ElevatedButton(
                key: const Key('community_confirm_report_btn'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.coralDark,
                  foregroundColor: AppColors.branco,
                ),
                onPressed: () => Navigator.of(context).pop(selectedReason),
                child: const Text('Ocultar e denunciar'),
              ),
            ],
          );
        },
      ),
    );

    if (confirmedReason == null || !mounted) return;
    await _viewModel.reportMessage(message, confirmedReason);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (BuildContext context, _) {
        return Scaffold(
          appBar: AppBar(
            title: Text(
              _viewModel.hasJoined
                  ? 'Roda · ${_viewModel.activeRoom?.name ?? 'Conversa'}'
                  : 'Roda de conversa',
            ),
            actions: <Widget>[
              if (_viewModel.hasJoined)
                IconButton(
                  tooltip: 'Ver combinados da roda',
                  onPressed: _showRulesDialog,
                  icon: const Icon(Icons.shield_outlined),
                ),
              const Padding(
                padding: EdgeInsets.only(right: 12),
                child: QuickExitButton(compact: true),
              ),
            ],
          ),
          body: _viewModel.hasJoined
              ? _buildChatBody(context)
              : _buildJoinBody(context),
        );
      },
    );
  }

  Widget _buildJoinBody(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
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
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.branco,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    'Espaço anônimo e moderado',
                    style: text.bodySmall?.copyWith(
                      color: AppColors.roxoEscuro,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text('Entre só com um apelido', style: text.headlineMedium),
                const SizedBox(height: 6),
                Text(
                  'Você não precisa criar conta nem informar seu nome real. Escolha um apelido para trocar apoio com outras mulheres.',
                  style: text.bodyMedium,
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          TextFormField(
            key: const Key('community_nickname_input'),
            controller: _nickController,
            textInputAction: TextInputAction.done,
            decoration: const InputDecoration(
              labelText: 'Escolha seu apelido *',
              hintText: 'Ex.: Brisa, Lótus, Margarida',
            ),
            onChanged: (_) {
              if (_joinError != null) setState(() => _joinError = null);
            },
          ),
          const SizedBox(height: 10),
          Text(
            'Sugestões rápidas:',
            style: text.bodySmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: CommunitySafetyGuard.nicknameSuggestions
                .take(6)
                .map<Widget>(
                  (String suggestion) => ActionChip(
                    key: Key('community_suggest_$suggestion'),
                    label: Text(suggestion),
                    onPressed: () {
                      _nickController.text = suggestion;
                      setState(() => _joinError = null);
                    },
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 18),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Combinados de segurança',
                    style: text.titleMedium?.copyWith(
                      color: AppColors.roxoEscuro,
                    ),
                  ),
                  const SizedBox(height: 8),
                  for (final String rule
                      in CommunitySafetyGuard.rules) ...<Widget>[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const Icon(
                          Icons.check_circle_outline_rounded,
                          size: 16,
                          color: AppColors.sucesso,
                        ),
                        const SizedBox(width: 8),
                        Expanded(child: Text(rule, style: text.bodyMedium)),
                      ],
                    ),
                    const SizedBox(height: 6),
                  ],
                  const SizedBox(height: 6),
                  CheckboxListTile(
                    key: const Key('community_rules_checkbox'),
                    value: _viewModel.rulesAccepted,
                    onChanged: (bool? v) {
                      _viewModel.setRulesAccepted(v ?? false);
                      if (_joinError != null) setState(() => _joinError = null);
                    },
                    controlAffinity: ListTileControlAffinity.leading,
                    contentPadding: EdgeInsets.zero,
                    title: const Text(
                      'Li e concordo com os combinados da Roda de Conversa.',
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_joinError != null) ...<Widget>[
            const SizedBox(height: 12),
            Semantics(
              liveRegion: true,
              child: StatusBanner(
                key: const Key('community_join_error'),
                type: StatusBannerType.error,
                title: _joinError!,
              ),
            ),
          ],
          const SizedBox(height: 16),
          AppCoralButton(
            key: const Key('community_join_btn'),
            label: 'Entrar na roda',
            icon: Icons.forum_outlined,
            fullWidth: true,
            onPressed: _submitJoin,
          ),
        ],
      ),
    );
  }

  Widget _buildChatBody(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final ExternalLauncherService launcher =
        context.read<ExternalLauncherService>();
    final CommunityRoomModel? room = _viewModel.activeRoom;

    return Column(
      children: <Widget>[
        // Seletor horizontal das 4 rodas
        Container(
          color: AppColors.superficieSuave,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _viewModel.rooms.map<Widget>((CommunityRoomModel r) {
                    final bool active = r.slug == _viewModel.activeRoomSlug;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        key: Key('community_room_${r.slug}'),
                        selected: active,
                        label: Text(r.name),
                        avatar: Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: active ? AppColors.branco : r.color,
                            shape: BoxShape.circle,
                          ),
                        ),
                        onSelected: (_) => _viewModel.selectRoom(r.slug),
                      ),
                    );
                  }).toList(),
                ),
              ),
              if (room != null) ...<Widget>[
                const SizedBox(height: 6),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        room.description,
                        style: text.bodySmall,
                      ),
                    ),
                    Text(
                      'Você: ${_viewModel.nickname}',
                      style: text.bodySmall?.copyWith(
                        color: AppColors.roxoEscuro,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),

        // Badge explícito quando em modo de demonstração
        if (_viewModel.isDemoMode)
          const Padding(
            padding: EdgeInsets.fromLTRB(14, 10, 14, 0),
            child: StatusBanner(
              key: Key('community_demo_banner'),
              type: StatusBannerType.info,
              title: 'Modo de demonstração',
              message:
                  'As mensagens e denúncias abaixo são simuladas localmente neste dispositivo.',
            ),
          ),

        // Alerta de PII bloqueada, confirmação, falha de entrega ou risco 190/188
        if (_viewModel.bannerMessage != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
            child: Semantics(
              liveRegion: true,
              child: StatusBanner(
                key: const Key('community_alert_banner'),
                type: switch (_viewModel.bannerSeverity) {
                  CommunityBannerSeverity.error => StatusBannerType.error,
                  CommunityBannerSeverity.success => StatusBannerType.success,
                  CommunityBannerSeverity.info => StatusBannerType.info,
                  CommunityBannerSeverity.warning => StatusBannerType.warning,
                },
                title: _viewModel.activeRiskSignal != null
                    ? 'Apoio imediato disponível'
                    : switch (_viewModel.bannerSeverity) {
                        CommunityBannerSeverity.error => 'Falha na entrega',
                        CommunityBannerSeverity.success => 'Confirmado',
                        _ => 'Aviso de segurança',
                      },
                message: _viewModel.bannerMessage,
                action: Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: <Widget>[
                    if (_viewModel.activeRiskSignal ==
                        CommunityRiskSignal.perigoAgora)
                      AppCoralButton(
                        label: 'Ligar 190 agora',
                        icon: Icons.call_rounded,
                        onPressed: () => launcher.dialPhone('190'),
                      ),
                    if (_viewModel.activeRiskSignal ==
                        CommunityRiskSignal.riscoVida) ...<Widget>[
                      AppDarkButton(
                        label: 'Ligar 188 (CVV)',
                        icon: Icons.call_rounded,
                        onPressed: () => launcher.dialPhone('188'),
                      ),
                      AppOutlineButton(
                        label: 'Ligar 190',
                        onPressed: () => launcher.dialPhone('190'),
                      ),
                    ],
                    TextButton(
                      onPressed: _viewModel.clearBanner,
                      child: const Text('Fechar'),
                    ),
                  ],
                ),
              ),
            ),
          ),

        // Lista de mensagens ou estado de erro de conexão
        Expanded(
          child: _viewModel.isLoading && room == null
              ? const Center(child: CircularProgressIndicator())
              : _viewModel.loadError != null && room == null
                  ? ErrorRetryView(
                      key: const Key('community_load_error'),
                      message: _viewModel.loadError!,
                      onRetry: _viewModel.loadRooms,
                    )
                  : RefreshIndicator(
                  onRefresh: _viewModel.loadRooms,
                  child: ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.fromLTRB(14, 12, 14, 16),
                    itemCount: room?.messages.length ?? 0,
                    itemBuilder: (BuildContext context, int index) {
                      final CommunityMessageModel msg = room!.messages[index];
                      if (_viewModel.isHidden(msg.id)) {
                        return Container(
                          key: Key('community_hidden_${msg.id}'),
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.superficieSuave,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text(
                            'Mensagem ocultada para você. A moderação vai revisar.',
                            style: text.bodySmall?.copyWith(
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        );
                      }

                      return _MessageBubble(
                        message: msg,
                        supported: _viewModel.isSupported(msg.id),
                        onSupport: () => _viewModel.toggleSupport(msg),
                        onReport: () => _showReportDialog(msg),
                      );
                    },
                  ),
                ),
        ),

        // Respostas rápidas acolhedoras
        SizedBox(
          height: 44,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: CommunitySafetyGuard.quickReplies.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (BuildContext context, int index) {
              final String reply = CommunitySafetyGuard.quickReplies[index];
              return ActionChip(
                label: Text(reply),
                onPressed: _viewModel.isSending
                    ? null
                    : () => _sendMessage(reply),
              );
            },
          ),
        ),

        // Compositor de mensagem
        SafeArea(
          top: false,
          child: Container(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
            decoration: const BoxDecoration(
              color: AppColors.branco,
              border: Border(top: BorderSide(color: AppColors.roxoClaro)),
            ),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: TextField(
                    key: const Key('community_message_input'),
                    controller: _msgController,
                    maxLines: 3,
                    minLines: 1,
                    textInputAction: TextInputAction.send,
                    decoration: const InputDecoration(
                      hintText: 'Escreva com acolhimento (sem dados pessoais)...',
                      isDense: true,
                    ),
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  key: const Key('community_send_btn'),
                  tooltip: 'Enviar mensagem',
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.roxoEscuro,
                    foregroundColor: AppColors.branco,
                    minimumSize: const Size(48, 48),
                  ),
                  onPressed: _viewModel.isSending ? null : () => _sendMessage(),
                  icon: const Icon(Icons.send_rounded),
                ),
                IconButton(
                  tooltip: 'Sair da roda',
                  onPressed: () => context.go(AppRoutes.inicio),
                  icon: const Icon(Icons.exit_to_app_rounded),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({
    required this.message,
    required this.supported,
    required this.onSupport,
    required this.onReport,
  });

  final CommunityMessageModel message;
  final bool supported;
  final VoidCallback onSupport;
  final VoidCallback onReport;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final bool isMod = message.isModeration;
    final bool isMine = message.isMine;
    final Color avatarColor = isMod
        ? AppColors.roxoEscuro
        : CommunitySafetyGuard.colorForName(message.author);
    final Color bubbleColor = isMod
        ? AppColors.lilasClaro
        : isMine
            ? AppColors.coralSoft
            : AppColors.branco;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          ExcludeSemantics(
            child: CircleAvatar(
              radius: 18,
              backgroundColor: avatarColor,
              child: Text(
                isMod
                    ? '★'
                    : (message.author.isNotEmpty
                        ? message.author[0].toUpperCase()
                        : '?'),
                style: const TextStyle(
                  color: AppColors.branco,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: bubbleColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isMod ? AppColors.roxoEscuro : AppColors.roxoClaro,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          isMod
                              ? 'Moderação Elas por Elas'
                              : isMine
                                  ? '${message.author} (você)'
                                  : message.author,
                          style: text.labelLarge?.copyWith(
                            color: isMod
                                ? AppColors.roxoEscuro
                                : AppColors.texto,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      Text(
                        message.formattedTime,
                        style: text.bodySmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(message.text, style: text.bodyMedium),
                  if (!isMine && !isMod) ...<Widget>[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: <Widget>[
                        TextButton(
                          key: Key('community_support_${message.id}'),
                          style: TextButton.styleFrom(
                            minimumSize: const Size(48, 36),
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                          ),
                          onPressed: onSupport,
                          child: Text(
                            supported
                                ? '💜 Apoiado (${message.supportsCount})'
                                : message.supportsCount > 0
                                    ? '💜 Apoiar (${message.supportsCount})'
                                    : '💜 Apoiar',
                          ),
                        ),
                        TextButton(
                          key: Key('community_report_${message.id}'),
                          style: TextButton.styleFrom(
                            minimumSize: const Size(48, 36),
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            foregroundColor: AppColors.textoSuave,
                          ),
                          onPressed: onReport,
                          child: const Text('Denunciar'),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
