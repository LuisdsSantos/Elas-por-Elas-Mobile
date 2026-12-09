import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../data/services/external_launcher_service.dart';
import '../../../../domain/constants/support_catalog.dart';
import '../../../../domain/models/support_result_item.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/save_support_button.dart';

/// Card unificado de resultado (Unidade Pública ou Profissional Voluntária)
/// exibido após a triagem (US-04.4), com ações diretas em 1 toque.
class SupportResultCard extends StatefulWidget {
  const SupportResultCard({
    super.key,
    required this.item,
    this.onOpenMap,
  });

  final SupportResultItem item;
  final VoidCallback? onOpenMap;

  @override
  State<SupportResultCard> createState() => _SupportResultCardState();
}

class _SupportResultCardState extends State<SupportResultCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final SupportResultItem item = widget.item;
    final TextTheme text = Theme.of(context).textTheme;
    final ExternalLauncherService launcher =
        context.read<ExternalLauncherService>();
    final Color badgeColor =
        item.isUnit ? AppColors.roxoEscuro : AppColors.marrom;
    final Color badgeBg =
        item.isUnit ? AppColors.lilasClaro : AppColors.coralSoft;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            // Selo tipo + Verificado
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: badgeBg,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    item.isUnit ? 'Serviço público' : 'Voluntária',
                    style: text.bodySmall?.copyWith(
                      color: badgeColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    const Icon(
                      Icons.verified_user_rounded,
                      size: 16,
                      color: AppColors.sucesso,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Verificado',
                      style: text.bodySmall?.copyWith(
                        color: AppColors.sucesso,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              item.nome,
              style: text.titleMedium?.copyWith(color: AppColors.roxoEscuro),
            ),
            const SizedBox(height: 6),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Padding(
                  padding: EdgeInsets.only(top: 2),
                  child: Icon(
                    Icons.location_on_outlined,
                    size: 17,
                    color: AppColors.textoSuave,
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(item.displayLocation, style: text.bodyMedium),
                ),
              ],
            ),
            if (item.modalidades.isNotEmpty) ...<Widget>[
              const SizedBox(height: 6),
              Text(
                item.modalidades
                    .map(SupportCatalog.modalityLabel)
                    .join(' · '),
                style: text.bodySmall?.copyWith(
                  color: AppColors.roxoEscuro,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
            if (item.servicosCodigos.isNotEmpty) ...<Widget>[
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: item.servicosCodigos
                    .map<Widget>(
                      (String code) => Container(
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
                          SupportCatalog.serviceLabel(code),
                          style: text.bodySmall?.copyWith(
                            color: AppColors.texto,
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ],
            const SizedBox(height: 8),
            Semantics(
              button: true,
              expanded: _expanded,
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () => setState(() => _expanded = !_expanded),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          _expanded ? 'Ocultar detalhes' : 'Ver detalhes',
                          style: text.labelMedium?.copyWith(
                            color: AppColors.roxoEscuro,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Icon(
                          _expanded
                              ? Icons.keyboard_arrow_up_rounded
                              : Icons.keyboard_arrow_down_rounded,
                          size: 18,
                          color: AppColors.roxoEscuro,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            if (_expanded) ...<Widget>[
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.superficieSuave,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    if (item.descricao.isNotEmpty) ...<Widget>[
                      Text(
                        'Sobre',
                        style: text.bodySmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(item.descricao, style: text.bodyMedium),
                      const SizedBox(height: 8),
                    ],
                    if (item.registroProfissional != null &&
                        item.registroProfissional!.isNotEmpty) ...<Widget>[
                      Text(
                        'Registro profissional: ${item.registroProfissional}',
                        style: text.bodySmall,
                      ),
                      const SizedBox(height: 4),
                    ],
                    if (item.horarioFuncionamento != null &&
                        item.horarioFuncionamento!.isNotEmpty) ...<Widget>[
                      Text(
                        'Horário: ${item.horarioFuncionamento}',
                        style: text.bodySmall,
                      ),
                      const SizedBox(height: 4),
                    ],
                    Text(
                      'Verificado em: ${SupportCatalog.formatDateBr(item.verificadoEm)}',
                      style: text.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                if (item.telefone.isNotEmpty)
                  AppDarkButton(
                    label: item.telefone,
                    icon: Icons.call_rounded,
                    onPressed: () => launcher.dialPhone(item.telefone),
                  ),
                if (item.hasWhatsApp && item.telefone.isNotEmpty)
                  AppOutlineButton(
                    label: 'WhatsApp',
                    icon: Icons.chat_bubble_outline_rounded,
                    onPressed: () => launcher.openWhatsApp(item.telefone),
                  ),
                if (item.isUnit &&
                    item.hasCoordinates &&
                    widget.onOpenMap != null)
                  AppOutlineButton(
                    label: 'Ver no mapa',
                    icon: Icons.map_outlined,
                    onPressed: widget.onOpenMap,
                  ),
                SaveSupportButton(
                  targetId: item.id,
                  isUnit: item.isUnit,
                  redirectPath: AppRoutes.triagem,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
