import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../data/models/profissional_model.dart';
import '../../../../data/services/external_launcher_service.dart';
import '../../../../domain/constants/support_catalog.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/save_support_button.dart';

/// Card de profissional voluntária verificada (US-06.1).
class VolunteerCard extends StatelessWidget {
  const VolunteerCard({
    super.key,
    required this.volunteer,
    required this.onViewProfile,
    this.showSaveButton = true,
  });

  final ProfissionalModel volunteer;
  final VoidCallback onViewProfile;
  final bool showSaveButton;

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

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final Color areaColor = AppColors.colorForVolunteerArea(volunteer.area);
    final ExternalLauncherService launcher =
        context.read<ExternalLauncherService>();
    final String profession =
        volunteer.profissao ?? SupportCatalog.areaLabel(volunteer.area);
    final bool hasWhatsApp = volunteer.modalidades.contains('WHATSAPP');
    final String phone = volunteer.telefone ?? '';

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onViewProfile,
        child: Container(
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(color: areaColor, width: 4),
            ),
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  ExcludeSemantics(
                    child: CircleAvatar(
                      radius: 24,
                      backgroundColor: areaColor.withAlpha(34),
                      child: Text(
                        _initials(volunteer.nome),
                        style: text.titleSmall?.copyWith(color: areaColor),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          volunteer.nome,
                          style: text.titleMedium?.copyWith(
                            color: AppColors.roxoEscuro,
                          ),
                        ),
                        Text(
                          volunteer.registroProfissional != null &&
                                  volunteer.registroProfissional!.isNotEmpty
                              ? '$profession · ${volunteer.registroProfissional}'
                              : profession,
                          style: text.bodySmall?.copyWith(
                            color: AppColors.textoSuave,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Tooltip(
                    message:
                        'Verificada em ${SupportCatalog.formatDateBr(volunteer.verificadoEm)}',
                    child: const Icon(
                      Icons.verified_user_rounded,
                      color: AppColors.sucesso,
                      size: 20,
                    ),
                  ),
                ],
              ),
              if (volunteer.biografia != null &&
                  volunteer.biografia!.trim().isNotEmpty) ...<Widget>[
                const SizedBox(height: 10),
                Text(
                  volunteer.biografia!.trim(),
                  style: text.bodyMedium,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              if (volunteer.modalidades.isNotEmpty) ...<Widget>[
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: volunteer.modalidades
                      .map<Widget>(
                        (String m) => Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.superficieSuave,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: AppColors.roxoClaro),
                          ),
                          child: Text(
                            SupportCatalog.modalityLabel(m),
                            style: text.bodySmall?.copyWith(
                              color: AppColors.roxoEscuro,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ],
              const SizedBox(height: 10),
              Wrap(
                spacing: 14,
                runSpacing: 6,
                children: <Widget>[
                  if (volunteer.municipio.isNotEmpty)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        const Icon(
                          Icons.location_on_outlined,
                          size: 16,
                          color: AppColors.textoSuave,
                        ),
                        const SizedBox(width: 4),
                        Text(volunteer.municipio, style: text.bodySmall),
                      ],
                    ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      const Icon(
                        Icons.schedule_rounded,
                        size: 16,
                        color: AppColors.textoSuave,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        volunteer.disponibilidade?.trim().isNotEmpty == true
                            ? volunteer.disponibilidade!.trim()
                            : 'A combinar',
                        style: text.bodySmall,
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  AppOutlineButton(
                    label: 'Ver perfil',
                    onPressed: onViewProfile,
                  ),
                  if (hasWhatsApp && phone.isNotEmpty)
                    AppDarkButton(
                      label: 'WhatsApp',
                      icon: Icons.chat_bubble_outline_rounded,
                      onPressed: () => launcher.openWhatsApp(phone),
                    ),
                  if (phone.isNotEmpty)
                    hasWhatsApp
                        ? AppOutlineButton(
                            label: 'Ligar',
                            icon: Icons.call_rounded,
                            onPressed: () => launcher.dialPhone(phone),
                          )
                        : AppDarkButton(
                            label: 'Ligar',
                            icon: Icons.call_rounded,
                            onPressed: () => launcher.dialPhone(phone),
                          ),
                  if (showSaveButton)
                    SaveSupportButton(
                      targetId: volunteer.id,
                      isUnit: false,
                      redirectPath: AppRoutes.voluntarias,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
