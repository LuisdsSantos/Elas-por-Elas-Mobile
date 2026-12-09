import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/route_models.dart';
import '../../../../domain/use_cases/geo_utils.dart';
import '../../../core/theme/app_colors.dart';

/// Card flutuante de resumo da rota traçada via OSRM (US-05.5),
/// fiel ao `.map-route` entregue em 08/12/2026 (`mapa.html`).
class RouteSummaryCard extends StatelessWidget {
  const RouteSummaryCard({
    super.key,
    required this.isCalculating,
    required this.travelMode,
    required this.onChangeMode,
    required this.onClear,
    required this.onOpenExternalMaps,
    this.route,
    this.calculatingDestinationName,
    this.calculatingIsNearest = false,
  });

  final bool isCalculating;
  final TravelMode travelMode;
  final ValueChanged<TravelMode> onChangeMode;
  final VoidCallback onClear;
  final VoidCallback onOpenExternalMaps;
  final RouteResult? route;
  final String? calculatingDestinationName;
  final bool calculatingIsNearest;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final bool isNearest = route?.isNearest ?? calculatingIsNearest;
    final String destinationName =
        route?.destinationName ?? calculatingDestinationName ?? '';

    String metricsText;
    if (isCalculating) {
      metricsText = 'Calculando trajeto pelas ruas…';
    } else if (route != null && route!.byStreets) {
      metricsText =
          '${GeoUtils.formatMeters(route!.distanceMeters)} · ${GeoUtils.formatDuration(route!.durationSeconds)} ${route!.mode.label}';
    } else if (route != null) {
      metricsText =
          '${GeoUtils.formatMeters(route!.distanceMeters)} em linha reta · rota por ruas indisponível, use o Google Maps';
    } else {
      metricsText = '';
    }

    return Material(
      key: const Key('map_route_card'),
      elevation: 6,
      borderRadius: BorderRadius.circular(18),
      color: AppColors.branco,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.roxoClaro),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: isNearest ? AppColors.coralSoft : AppColors.lilasClaro,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    isNearest ? 'Ponto mais próximo' : 'Rota no mapa',
                    style: text.bodySmall?.copyWith(
                      color: isNearest
                          ? AppColors.marrom
                          : AppColors.roxoEscuro,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const Spacer(),
                IconButton(
                  key: const Key('map_route_clear'),
                  tooltip: 'Limpar rota',
                  onPressed: onClear,
                  icon: const Icon(Icons.close_rounded, size: 20),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              destinationName,
              style: text.titleSmall?.copyWith(color: AppColors.roxoEscuro),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Semantics(
              container: true,
              liveRegion: true,
              child: Row(
                children: <Widget>[
                  if (isCalculating) ...<Widget>[
                    const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    child: Text(
                      metricsText,
                      key: const Key('map_route_metrics'),
                      style: text.bodySmall?.copyWith(color: AppColors.texto),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                _ModeTogglePill(
                  key: const Key('map_mode_driving'),
                  label: 'Carro',
                  icon: Icons.directions_car_outlined,
                  active: travelMode == TravelMode.driving,
                  onTap: () => onChangeMode(TravelMode.driving),
                ),
                _ModeTogglePill(
                  key: const Key('map_mode_foot'),
                  label: 'A pé',
                  icon: Icons.directions_walk_rounded,
                  active: travelMode == TravelMode.foot,
                  onTap: () => onChangeMode(TravelMode.foot),
                ),
                TextButton.icon(
                  key: const Key('map_route_gmaps'),
                  onPressed: onOpenExternalMaps,
                  icon: const Icon(Icons.open_in_new_rounded, size: 16),
                  label: const Text('Maps'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ModeTogglePill extends StatelessWidget {
  const _ModeTogglePill({
    super.key,
    required this.label,
    required this.icon,
    required this.active,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color bg = active ? AppColors.roxoEscuro : AppColors.superficieSuave;
    final Color fg = active ? AppColors.branco : AppColors.roxoEscuro;

    return Semantics(
      button: true,
      selected: active,
      child: Material(
        color: bg,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(icon, size: 16, color: fg),
                  const SizedBox(width: 5),
                  Text(
                    label,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: fg,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Utilitário para construir a coordenada de destino da rota atual.
LatLng? resolveRouteTarget(RouteResult? route) => route?.destinationLatLng;
