import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../data/models/profissional_model.dart';
import '../../../../data/services/external_launcher_service.dart';
import '../../../../domain/constants/support_catalog.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/save_support_button.dart';
import '../../../core/widgets/status_banner.dart';

/// Modal de perfil completo da voluntária (US-06.2) com orientações de segurança
/// antes do primeiro contato e ação de aviso à equipe (US-06.3).
class VolunteerDetailSheet extends StatefulWidget {
  const VolunteerDetailSheet({
    super.key,
    required this.volunteer,
  });

  final ProfissionalModel volunteer;

  static Future<void> show(BuildContext context, ProfissionalModel volunteer) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColors.branco,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (BuildContext context) =>
          VolunteerDetailSheet(volunteer: volunteer),
    );
  }

  @override
  State<VolunteerDetailSheet> createState() => _VolunteerDetailSheetState();
}

class _VolunteerDetailSheetState extends State<VolunteerDetailSheet> {
  bool _reported = false;

  String _initials(String name) {
    final List<String> parts = name
        .replaceAll(RegExp(r'\(.*?\)'), '')
        .trim()
        .split(RegExp(r'\s+'))
        .where((String p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'V';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  Future<void> _confirmReport() async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Avisar a equipe sobre este perfil?'),
        content: const Text(
          'Use esta opção se a profissional cobrou pelo atendimento, '
          'se os dados estiverem incorretos ou se algo não pareceu seguro.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            key: const Key('confirm_volunteer_report'),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Enviar aviso'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      setState(() => _reported = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ProfissionalModel v = widget.volunteer;
    final TextTheme text = Theme.of(context).textTheme;
    final Color areaColor = AppColors.colorForVolunteerArea(v.area);
    final ExternalLauncherService launcher =
        context.read<ExternalLauncherService>();
    final String profession =
        v.profissao ?? SupportCatalog.areaLabel(v.area);
    final String phone = v.telefone ?? '';
    final bool hasWhatsApp = v.modalidades.contains('WHATSAPP');

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      minChildSize: 0.55,
      maxChildSize: 0.95,
      builder: (BuildContext context, ScrollController scrollController) {
        return ListView(
          controller: scrollController,
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: <Widget>[
            Center(
              child: Container(
                width: 42,
                height: 5,
                decoration: BoxDecoration(
                  color: AppColors.cinzaLinha,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                CircleAvatar(
                  radius: 30,
                  backgroundColor: areaColor.withAlpha(34),
                  child: Text(
                    _initials(v.nome),
                    style: text.titleLarge?.copyWith(color: areaColor),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: areaColor.withAlpha(28),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          SupportCatalog.areaLabel(v.area),
                          style: text.bodySmall?.copyWith(
                            color: areaColor,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        v.nome,
                        style: text.titleLarge,
                      ),
                      Text(
                        v.registroProfissional != null &&
                                v.registroProfissional!.isNotEmpty
                            ? '$profession · ${v.registroProfissional}'
                            : profession,
                        style: text.bodySmall,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Fechar perfil',
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: 14),
            StatusBanner(
              type: StatusBannerType.success,
              title:
                  'Registro verificado pela equipe em ${SupportCatalog.formatDateBr(v.verificadoEm)}',
            ),
            const SizedBox(height: 16),
            Text('Sobre', style: text.titleMedium),
            const SizedBox(height: 6),
            Text(
              v.biografia?.trim().isNotEmpty == true
                  ? v.biografia!.trim()
                  : 'Profissional voluntária da rede Elas por Elas.',
              style: text.bodyLarge,
            ),
            if (v.servicos.isNotEmpty) ...<Widget>[
              const SizedBox(height: 16),
              Text('Como pode te ajudar', style: text.titleMedium),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: v.servicos
                    .map<Widget>(
                      (s) => Chip(
                        label: Text(SupportCatalog.serviceLabel(s.codigo)),
                      ),
                    )
                    .toList(),
              ),
            ],
            const SizedBox(height: 16),
            _InfoRow(
              icon: Icons.support_agent_outlined,
              label: 'Atendimento',
              value: v.modalidades.isEmpty
                  ? 'A combinar'
                  : v.modalidades
                      .map(SupportCatalog.modalityLabel)
                      .join(' · '),
            ),
            const SizedBox(height: 10),
            _InfoRow(
              icon: Icons.schedule_rounded,
              label: 'Disponibilidade',
              value: v.disponibilidade?.trim().isNotEmpty == true
                  ? v.disponibilidade!.trim()
                  : 'A combinar',
            ),
            const SizedBox(height: 10),
            _InfoRow(
              icon: Icons.location_on_outlined,
              label: 'Onde',
              value:
                  '${v.endereco?.trim().isNotEmpty == true ? v.endereco!.trim() : 'Atendimento à distância'}'
                  '${v.municipio.isNotEmpty ? ' · ${v.municipio}' : ''}',
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.lilasClaro,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Antes do primeiro contato',
                    style: text.titleSmall?.copyWith(
                      color: AppColors.roxoEscuro,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text('• Diga que encontrou a profissional pelo Elas por Elas.'),
                  const SizedBox(height: 4),
                  const Text('• Você não precisa contar sua história logo de início.'),
                  const SizedBox(height: 4),
                  const Text('• O atendimento é gratuito. Ninguém pode cobrar por ele.'),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: <Widget>[
                if (hasWhatsApp && phone.isNotEmpty)
                  AppDarkButton(
                    label: 'Conversar no WhatsApp',
                    icon: Icons.chat_bubble_outline_rounded,
                    onPressed: () => launcher.openWhatsApp(phone),
                  ),
                if (phone.isNotEmpty)
                  AppOutlineButton(
                    label: 'Ligar ($phone)',
                    icon: Icons.call_rounded,
                    onPressed: () => launcher.dialPhone(phone),
                  ),
                SaveSupportButton(
                  targetId: v.id,
                  isUnit: false,
                  redirectPath: AppRoutes.voluntarias,
                ),
              ],
            ),
            const SizedBox(height: 18),
            const Divider(),
            if (_reported)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: StatusBanner(
                  key: Key('volunteer_report_feedback'),
                  type: StatusBannerType.info,
                  title: 'Obrigada por avisar.',
                  message: 'A equipe vai revisar este perfil com prioridade.',
                ),
              )
            else
              Center(
                child: TextButton.icon(
                  key: const Key('volunteer_report_button'),
                  onPressed: _confirmReport,
                  icon: const Icon(
                    Icons.flag_outlined,
                    size: 18,
                    color: AppColors.textoSuave,
                  ),
                  label: Text(
                    'Algo errado com este perfil? Avisar a equipe',
                    style: text.bodySmall?.copyWith(
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(icon, size: 19, color: AppColors.roxoEscuro),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                label,
                style: text.bodySmall?.copyWith(fontWeight: FontWeight.w700),
              ),
              Text(value, style: text.bodyMedium),
            ],
          ),
        ),
      ],
    );
  }
}
