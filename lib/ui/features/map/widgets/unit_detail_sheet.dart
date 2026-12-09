import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../data/models/unidade_apoio_model.dart';
import '../../../../data/services/external_launcher_service.dart';
import '../../../../domain/constants/support_catalog.dart';
import '../../../../domain/use_cases/geo_utils.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/save_support_button.dart';
import 'unit_marker_pin.dart';

/// Bottom Sheet de detalhes de um ponto de apoio no mapa (US-05.6).
class UnitDetailSheet extends StatelessWidget {
  const UnitDetailSheet({
    super.key,
    required this.unit,
    required this.onTraceRoute,
    required this.onOpenMaps,
    this.distanceKm,
  });

  final UnidadeApoioModel unit;
  final double? distanceKm;
  final VoidCallback onTraceRoute;
  final VoidCallback onOpenMaps;

  static Future<void> show(
    BuildContext context, {
    required UnidadeApoioModel unit,
    required VoidCallback onTraceRoute,
    required VoidCallback onOpenMaps,
    double? distanceKm,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColors.branco,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (BuildContext context) => UnitDetailSheet(
        unit: unit,
        distanceKm: distanceKm,
        onTraceRoute: onTraceRoute,
        onOpenMaps: onOpenMaps,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final ExternalLauncherService launcher =
        context.read<ExternalLauncherService>();
    final String category = unit.resolvedCategory;
    final Color catColor = AppColors.colorForUnitCategory(category);
    final String phone = unit.telefone ?? '';
    final bool hasWhatsApp = unit.modalidades.contains('WHATSAPP');

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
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
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              Expanded(
                child: Wrap(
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
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Icon(
                            iconForUnitCategory(category),
                            size: 14,
                            color: catColor,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            SupportCatalog.unitCategoryLabel(category),
                            style: text.bodySmall?.copyWith(
                              color: catColor,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (distanceKm != null)
                      Text(
                        GeoUtils.formatKm(distanceKm!),
                        style: text.bodySmall?.copyWith(
                          color: AppColors.roxoEscuro,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Fechar',
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(unit.nome, style: text.titleLarge),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Icon(
                Icons.location_on_outlined,
                size: 18,
                color: AppColors.textoSuave,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '${unit.endereco ?? 'Endereço não informado'}'
                  '${unit.bairro != null && unit.bairro!.isNotEmpty ? ' · ${unit.bairro}' : ''}, ${unit.cidade}',
                  style: text.bodyMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: <Widget>[
              const Icon(
                Icons.schedule_rounded,
                size: 18,
                color: AppColors.textoSuave,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  unit.horarioFuncionamento ?? 'Consulte por telefone',
                  style: text.bodyMedium,
                ),
              ),
            ],
          ),
          if (unit.descricao != null &&
              unit.descricao!.trim().isNotEmpty) ...<Widget>[
            const SizedBox(height: 10),
            Text(unit.descricao!.trim(), style: text.bodyMedium),
          ],
          if (unit.servicos.isNotEmpty) ...<Widget>[
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: unit.servicos
                  .map<Widget>(
                    (s) => Chip(
                      label: Text(SupportCatalog.serviceLabel(s.codigo)),
                    ),
                  )
                  .toList(),
            ),
          ],
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              AppCoralButton(
                key: const Key('unit_sheet_trace_route'),
                label: 'Traçar rota',
                icon: Icons.near_me_outlined,
                onPressed: () {
                  Navigator.of(context).pop();
                  onTraceRoute();
                },
              ),
              if (phone.isNotEmpty)
                AppDarkButton(
                  label: 'Ligar',
                  icon: Icons.call_rounded,
                  onPressed: () => launcher.dialPhone(phone),
                ),
              if (hasWhatsApp && phone.isNotEmpty)
                AppOutlineButton(
                  label: 'WhatsApp',
                  icon: Icons.chat_bubble_outline_rounded,
                  onPressed: () => launcher.openWhatsApp(phone),
                ),
              AppOutlineButton(
                label: 'Google Maps',
                icon: Icons.open_in_new_rounded,
                onPressed: onOpenMaps,
              ),
              SaveSupportButton(
                targetId: unit.id,
                isUnit: true,
                redirectPath: AppRoutes.mapa,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
