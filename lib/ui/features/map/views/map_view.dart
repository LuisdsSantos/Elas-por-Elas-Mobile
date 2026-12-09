import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../data/models/unidade_apoio_model.dart';
import '../../../../data/repositories/support_network_repository.dart';
import '../../../../data/services/external_launcher_service.dart';
import '../../../../data/services/location_service.dart';
import '../../../../data/services/osrm_routing_service.dart';
import '../../../../domain/constants/support_catalog.dart';
import '../../../../domain/models/route_models.dart';
import '../../../../domain/use_cases/geo_utils.dart';
import '../../../core/safety/location_privacy_dialog.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/empty_state_view.dart';
import '../view_models/map_view_model.dart';
import '../widgets/route_summary_card.dart';
import '../widgets/unit_detail_sheet.dart';
import '../widgets/unit_marker_pin.dart';

/// Aba "Mapa" — Postos próximos com filtros, origem manual no mapa e rotas OSRM (EP-05).
class MapView extends StatefulWidget {
  const MapView({super.key});

  @override
  State<MapView> createState() => _MapViewState();
}

class _MapViewState extends State<MapView> {
  final MapController _mapController = MapController();
  final TextEditingController _searchController = TextEditingController();
  late final MapViewModel _viewModel;
  bool _privacyDialogShown = false;

  @override
  void initState() {
    super.initState();
    _viewModel = MapViewModel(
      networkRepository: context.read<SupportNetworkRepository>(),
      routingService: context.read<OsrmRoutingService>(),
      locationService: context.read<LocationService>(),
    );
    _viewModel.loadUnits();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _viewModel.dispose();
    _mapController.dispose();
    super.dispose();
  }

  Future<void> _handleLocateWithPrivacy() async {
    if (!_privacyDialogShown && _viewModel.userOrigin == null) {
      _privacyDialogShown = true;
      final LocationPrivacyChoice? choice =
          await LocationPrivacyDialog.show(context);
      if (!mounted || choice == null) return;
      if (choice == LocationPrivacyChoice.pickManually) {
        _viewModel.togglePickOrigin(true);
        return;
      }
    }

    await _viewModel.routeToNearest(forceGps: true);
    _fitCurrentRouteOrOrigin();
  }

  Future<void> _handleRouteToNearest() async {
    await _viewModel.routeToNearest();
    _fitCurrentRouteOrOrigin();
  }

  Future<void> _handleRouteToUnit(UnidadeApoioModel unit) async {
    await _viewModel.routeToUnit(unit);
    _fitCurrentRouteOrOrigin();
  }

  void _fitCurrentRouteOrOrigin() {
    if (!mounted) return;
    final RouteResult? route = _viewModel.activeRoute;
    if (route != null && route.points.length >= 2) {
      _mapController.fitCamera(
        CameraFit.coordinates(
          coordinates: route.points,
          padding: const EdgeInsets.fromLTRB(48, 170, 48, 220),
          maxZoom: 16,
        ),
      );
      return;
    }
    if (_viewModel.userOrigin != null) {
      _mapController.move(_viewModel.userOrigin!, 14);
    }
  }

  void _fitFilteredUnits() {
    final List<MapUnitEntry> entries = _viewModel.filteredUnits;
    if (entries.isEmpty) return;
    final List<MapUnitEntry> target = _viewModel.selectedMunicipio != null
        ? entries
        : entries.take(5).toList();
    final List<LatLng> points = target.map<LatLng>((e) => e.latLng).toList();
    if (_viewModel.userOrigin != null) {
      points.add(_viewModel.userOrigin!);
    }
    if (points.length == 1) {
      _mapController.move(points.first, 15);
    } else {
      _mapController.fitCamera(
        CameraFit.coordinates(
          coordinates: points,
          padding: const EdgeInsets.fromLTRB(48, 170, 48, 200),
          maxZoom: 15,
        ),
      );
    }
  }

  void _openUnitSheet(MapUnitEntry entry) {
    _viewModel.selectUnit(entry.unit.id);
    _mapController.move(entry.latLng, 15);
    final ExternalLauncherService launcher =
        context.read<ExternalLauncherService>();
    final LatLng? origin = _viewModel.userOrigin;

    UnitDetailSheet.show(
      context,
      unit: entry.unit,
      distanceKm: origin != null ? entry.distanceKm : null,
      onTraceRoute: () => _handleRouteToUnit(entry.unit),
      onOpenMaps: () => launcher.openMapsDirections(
        destLat: entry.latLng.latitude,
        destLng: entry.latLng.longitude,
        originLat: origin?.latitude,
        originLng: origin?.longitude,
        walking: _viewModel.travelMode == TravelMode.foot,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ExternalLauncherService launcher =
        context.read<ExternalLauncherService>();

    return ListenableBuilder(
      listenable: _viewModel,
      builder: (BuildContext context, _) {
        final List<MapUnitEntry> entries = _viewModel.filteredUnits;
        final RouteResult? route = _viewModel.activeRoute;
        final Color routeColor = _viewModel.travelMode == TravelMode.foot
            ? AppColors.coralDark
            : AppColors.roxoEscuro;

        return Stack(
          children: <Widget>[
            // Mapa nativo em tela cheia
            FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: GeoUtils.recifeCenter,
                initialZoom: 13,
                maxZoom: 19,
                minZoom: 6,
                onTap: (TapPosition tapPosition, LatLng point) async {
                  if (_viewModel.isPickingOrigin) {
                    await _viewModel.setManualOrigin(point);
                    _fitCurrentRouteOrOrigin();
                  }
                },
                onMapEvent: (MapEvent event) {
                  if (event is MapEventMoveEnd) {
                    _viewModel.updateMapCenter(event.camera.center);
                  }
                },
              ),
              children: <Widget>[
                TileLayer(
                  urlTemplate:
                      'https://server.arcgisonline.com/ArcGIS/rest/services/World_Street_Map/MapServer/tile/{z}/{y}/{x}',
                  userAgentPackageName: 'br.com.redeapoio.elas_por_elas_mobile',
                  maxZoom: 19,
                ),
                if (route != null && route.points.length >= 2)
                  PolylineLayer(
                    polylines: <Polyline>[
                      Polyline(
                        points: route.points,
                        color: AppColors.branco.withAlpha(230),
                        strokeWidth: 9,
                      ),
                      Polyline(
                        points: route.points,
                        color: routeColor,
                        strokeWidth: 5,
                        pattern: !route.byStreets
                            ? StrokePattern.dashed(segments: <double>[10, 10])
                            : route.mode == TravelMode.foot
                                ? const StrokePattern.dotted(spacingFactor: 1.8)
                                : const StrokePattern.solid(),
                      ),
                    ],
                  ),
                MarkerLayer(
                  markers: <Marker>[
                    for (final MapUnitEntry entry in entries)
                      Marker(
                        point: entry.latLng,
                        width: 52,
                        height: 58,
                        alignment: Alignment.topCenter,
                        child: UnitMarkerPin(
                          category: entry.unit.resolvedCategory,
                          selected: _viewModel.selectedUnitId == entry.unit.id,
                          label: entry.unit.nome,
                          onTap: () => _openUnitSheet(entry),
                        ),
                      ),
                    if (_viewModel.userOrigin != null)
                      Marker(
                        point: _viewModel.userOrigin!,
                        width: 32,
                        height: 32,
                        child: OriginMarkerPin(label: _viewModel.originLabel),
                      ),
                  ],
                ),
              ],
            ),

            // Controles superiores (busca, categorias e ações de rota/origem)
            Positioned(
              top: 10,
              left: 12,
              right: 12,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Material(
                    elevation: 4,
                    borderRadius: BorderRadius.circular(18),
                    color: AppColors.branco,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
                      child: Column(
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              const Icon(
                                Icons.search_rounded,
                                color: AppColors.textoSuave,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: TextField(
                                  key: const Key('map_search_input'),
                                  controller: _searchController,
                                  decoration: const InputDecoration(
                                    hintText: 'Pesquisar posto ou bairro',
                                    border: InputBorder.none,
                                    enabledBorder: InputBorder.none,
                                    focusedBorder: InputBorder.none,
                                    filled: false,
                                    isDense: true,
                                    contentPadding: EdgeInsets.zero,
                                  ),
                                  onChanged: _viewModel.setSearchQuery,
                                ),
                              ),
                              if (_viewModel.searchQuery.isNotEmpty)
                                IconButton(
                                  tooltip: 'Limpar busca',
                                  onPressed: () {
                                    _searchController.clear();
                                    _viewModel.setSearchQuery('');
                                  },
                                  icon: const Icon(Icons.close_rounded, size: 18),
                                ),
                              PopupMenuButton<String>(
                                tooltip: 'Filtrar município',
                                icon: Icon(
                                  Icons.location_city_rounded,
                                  color: _viewModel.selectedMunicipio != null
                                      ? AppColors.coralDark
                                      : AppColors.roxoEscuro,
                                ),
                                onSelected: (String value) {
                                  _viewModel.selectMunicipio(
                                    value.isEmpty ? null : value,
                                  );
                                  _fitFilteredUnits();
                                },
                                itemBuilder: (BuildContext context) =>
                                    <PopupMenuEntry<String>>[
                                  const PopupMenuItem<String>(
                                    value: '',
                                    child: Text('Todos os municípios'),
                                  ),
                                  ..._viewModel.availableMunicipios.map(
                                    (String city) => PopupMenuItem<String>(
                                      value: city,
                                      child: Text(city),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const Divider(height: 10),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: <Widget>[
                                _QuickMapActionButton(
                                  key: const Key('map_locate_btn'),
                                  icon: Icons.my_location_rounded,
                                  label: 'Minha localização',
                                  onTap: _handleLocateWithPrivacy,
                                ),
                                const SizedBox(width: 6),
                                _QuickMapActionButton(
                                  key: const Key('map_nearest_btn'),
                                  icon: Icons.near_me_outlined,
                                  label: 'Mais próximo',
                                  accent: true,
                                  onTap: _handleRouteToNearest,
                                ),
                                const SizedBox(width: 6),
                                _QuickMapActionButton(
                                  key: const Key('map_pick_origin_btn'),
                                  icon: Icons.pin_drop_outlined,
                                  label: _viewModel.isPickingOrigin
                                      ? 'Toque no mapa…'
                                      : 'Marcar origem',
                                  active: _viewModel.isPickingOrigin,
                                  onTap: _viewModel.togglePickOrigin,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Chips de categoria
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: <Widget>[
                        ChoiceChip(
                          label: const Text('Todos'),
                          selected: _viewModel.selectedCategory == null,
                          onSelected: (_) {
                            _viewModel.selectCategory(null);
                            _fitFilteredUnits();
                          },
                        ),
                        const SizedBox(width: 6),
                        for (final MapEntry<String, String> cat
                            in SupportCatalog.categoriasPosto.entries) ...<Widget>[
                          ChoiceChip(
                            key: Key('map_cat_${cat.key}'),
                            avatar: CircleAvatar(
                              radius: 5,
                              backgroundColor:
                                  AppColors.colorForUnitCategory(cat.key),
                            ),
                            label: Text(cat.value),
                            selected: _viewModel.selectedCategory == cat.key,
                            onSelected: (_) {
                              _viewModel.selectCategory(cat.key);
                              _fitFilteredUnits();
                            },
                          ),
                          const SizedBox(width: 6),
                        ],
                      ],
                    ),
                  ),

                  if (_viewModel.locationStatus != null ||
                      _viewModel.usingReferenceSeed ||
                      _viewModel.isFromCache) ...<Widget>[
                    const SizedBox(height: 6),
                    Material(
                      elevation: 2,
                      color: _viewModel.isPickingOrigin
                          ? AppColors.roxoEscuro
                          : AppColors.branco.withAlpha(242),
                      borderRadius: BorderRadius.circular(12),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        child: Text(
                          _viewModel.locationStatus ??
                              (_viewModel.usingReferenceSeed
                                  ? 'Sem conexão com a API · exibindo os 8 postos de referência de Pernambuco.'
                                  : 'Modo offline · dados salvos em ${SupportCatalog.formatDateBr(_viewModel.cachedAt)}.'),
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(
                                color: _viewModel.isPickingOrigin
                                    ? AppColors.branco
                                    : AppColors.texto,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),

            // Card flutuante de rota OSRM
            if (_viewModel.hasRouteCard)
              Positioned(
                left: 12,
                right: 12,
                bottom: 138,
                child: RouteSummaryCard(
                  isCalculating: _viewModel.isCalculatingRoute,
                  route: route,
                  calculatingDestinationName:
                      _viewModel.calculatingDestinationName,
                  calculatingIsNearest: _viewModel.calculatingIsNearest,
                  travelMode: _viewModel.travelMode,
                  onChangeMode: (TravelMode mode) async {
                    await _viewModel.setTravelMode(mode);
                    _fitCurrentRouteOrOrigin();
                  },
                  onClear: _viewModel.clearRoute,
                  onOpenExternalMaps: () {
                    final LatLng? dest = resolveRouteTarget(route);
                    if (dest == null) return;
                    launcher.openMapsDirections(
                      destLat: dest.latitude,
                      destLng: dest.longitude,
                      originLat: _viewModel.userOrigin?.latitude,
                      originLng: _viewModel.userOrigin?.longitude,
                      walking: _viewModel.travelMode == TravelMode.foot,
                    );
                  },
                ),
              ),

            // Lista deslizável de postos ordenados por proximidade
            DraggableScrollableSheet(
              initialChildSize: 0.22,
              minChildSize: 0.16,
              maxChildSize: 0.72,
              builder:
                  (BuildContext context, ScrollController scrollController) {
                return Material(
                  elevation: 10,
                  color: AppColors.branco,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(24),
                  ),
                  child: ListView(
                    controller: scrollController,
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
                    children: <Widget>[
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: AppColors.cinzaLinha,
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Text(
                            'Postos mais próximos',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(color: AppColors.roxoEscuro),
                          ),
                          Text(
                            '${entries.length} ${entries.length == 1 ? 'posto' : 'postos'}',
                            key: const Key('map_units_count'),
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(
                                  color: AppColors.coralDark,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Sua localização não é salva no Elas por Elas; ela é usada apenas para calcular o trajeto.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 12),
                      if (_viewModel.isLoading && entries.isEmpty)
                        const Padding(
                          padding: EdgeInsets.all(24),
                          child: Center(child: CircularProgressIndicator()),
                        )
                      else if (entries.isEmpty)
                        EmptyStateView(
                          icon: Icons.location_off_outlined,
                          title: 'Nenhum posto encontrado com esses filtros.',
                          message:
                              'Tente limpar os filtros ou ligue gratuitamente para o 180.',
                          action: AppCoralButton(
                            label: 'Ligar para o 180',
                            icon: Icons.call_rounded,
                            onPressed: () => launcher.dialPhone('180'),
                          ),
                        )
                      else
                        for (final MapUnitEntry entry in entries) ...<Widget>[
                          _MapUnitListTile(
                            entry: entry,
                            selected:
                                _viewModel.selectedUnitId == entry.unit.id,
                            showDistance: _viewModel.userOrigin != null,
                            onTap: () => _openUnitSheet(entry),
                            onRoute: () => _handleRouteToUnit(entry.unit),
                            onCall: entry.unit.telefone?.isNotEmpty == true
                                ? () => launcher.dialPhone(entry.unit.telefone!)
                                : null,
                          ),
                          const SizedBox(height: 10),
                        ],
                    ],
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }
}

class _QuickMapActionButton extends StatelessWidget {
  const _QuickMapActionButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.accent = false,
    this.active = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool accent;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final Color bg = active
        ? AppColors.roxoEscuro
        : accent
            ? AppColors.coralSoft
            : AppColors.superficieSuave;
    final Color fg = active
        ? AppColors.branco
        : accent
            ? AppColors.marrom
            : AppColors.roxoEscuro;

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

class _MapUnitListTile extends StatelessWidget {
  const _MapUnitListTile({
    required this.entry,
    required this.selected,
    required this.showDistance,
    required this.onTap,
    required this.onRoute,
    this.onCall,
  });

  final MapUnitEntry entry;
  final bool selected;
  final bool showDistance;
  final VoidCallback onTap;
  final VoidCallback onRoute;
  final VoidCallback? onCall;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final UnidadeApoioModel unit = entry.unit;
    final String category = unit.resolvedCategory;
    final Color catColor = AppColors.colorForUnitCategory(category);

    return Container(
      decoration: BoxDecoration(
        color: selected ? AppColors.lilasClaro : AppColors.superficieSuave,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: selected ? AppColors.roxoEscuro : AppColors.roxoClaro,
          width: selected ? 1.6 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  CircleAvatar(
                    radius: 16,
                    backgroundColor: catColor.withAlpha(32),
                    child: Icon(
                      iconForUnitCategory(category),
                      size: 16,
                      color: catColor,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          SupportCatalog.unitCategoryLabel(category),
                          style: text.bodySmall?.copyWith(
                            color: catColor,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          unit.nome,
                          style: text.titleSmall?.copyWith(
                            color: AppColors.roxoEscuro,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  if (showDistance)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.branco,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        GeoUtils.formatKm(entry.distanceKm),
                        style: text.bodySmall?.copyWith(
                          color: AppColors.roxoEscuro,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                '${unit.endereco ?? 'Endereço não informado'}'
                '${unit.bairro != null && unit.bairro!.isNotEmpty ? ' · ${unit.bairro}' : ''}, ${unit.cidade}',
                style: text.bodySmall,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: <Widget>[
                  TextButton.icon(
                    onPressed: onRoute,
                    icon: const Icon(Icons.near_me_outlined, size: 16),
                    label: const Text('Traçar rota'),
                  ),
                  if (onCall != null)
                    TextButton.icon(
                      onPressed: onCall,
                      icon: const Icon(Icons.call_rounded, size: 16),
                      label: Text(unit.telefone!),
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
