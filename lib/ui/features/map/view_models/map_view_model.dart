import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';

import '../../../../data/models/unidade_apoio_model.dart';
import '../../../../data/repositories/support_network_repository.dart';
import '../../../../data/seed/pernambuco_reference_units.dart';
import '../../../../data/services/location_service.dart';
import '../../../../data/services/osrm_routing_service.dart';
import '../../../../domain/constants/support_catalog.dart';
import '../../../../domain/models/route_models.dart';
import '../../../../domain/use_cases/geo_utils.dart';

/// Item do mapa combinando a unidade de apoio e a distância calculada.
class MapUnitEntry {
  const MapUnitEntry({
    required this.unit,
    required this.distanceKm,
  });

  final UnidadeApoioModel unit;
  final double distanceKm;

  LatLng get latLng => LatLng(unit.latitude!, unit.longitude!);
}

/// ViewModel MVVM para o Mapa de Postos Próximos e Rotas OSRM (EP-05).
class MapViewModel extends ChangeNotifier {
  MapViewModel({
    required SupportNetworkRepository networkRepository,
    required OsrmRoutingService routingService,
    required LocationService locationService,
  })  : _networkRepository = networkRepository,
        _routingService = routingService,
        _locationService = locationService;

  final SupportNetworkRepository _networkRepository;
  final OsrmRoutingService _routingService;
  final LocationService _locationService;

  List<UnidadeApoioModel> _units = <UnidadeApoioModel>[];
  bool _isLoading = false;
  bool _isFromCache = false;
  bool _usingReferenceSeed = false;
  DateTime? _cachedAt;

  String _searchQuery = '';
  String? _selectedCategory;
  String? _selectedMunicipio;
  String? _selectedUnitId;

  LatLng _mapCenter = GeoUtils.recifeCenter;
  LatLng? _userOrigin;
  String _originLabel = 'Você está aqui';
  bool _isPickingOrigin = false;
  UnidadeApoioModel? _pendingDestination;
  String? _locationStatus;

  TravelMode _travelMode = TravelMode.driving;
  RouteResult? _activeRoute;
  bool _isCalculatingRoute = false;
  String? _calculatingDestinationName;
  bool _calculatingIsNearest = false;
  int _routeRequestSeq = 0;

  bool get isLoading => _isLoading;
  bool get isFromCache => _isFromCache;
  bool get usingReferenceSeed => _usingReferenceSeed;
  DateTime? get cachedAt => _cachedAt;

  String get searchQuery => _searchQuery;
  String? get selectedCategory => _selectedCategory;
  String? get selectedMunicipio => _selectedMunicipio;
  String? get selectedUnitId => _selectedUnitId;

  LatLng get mapCenter => _mapCenter;
  LatLng? get userOrigin => _userOrigin;
  String get originLabel => _originLabel;
  bool get isPickingOrigin => _isPickingOrigin;
  String? get locationStatus => _locationStatus;

  TravelMode get travelMode => _travelMode;
  RouteResult? get activeRoute => _activeRoute;
  bool get isCalculatingRoute => _isCalculatingRoute;
  String? get calculatingDestinationName => _calculatingDestinationName;
  bool get calculatingIsNearest => _calculatingIsNearest;

  bool get hasRouteCard => _isCalculatingRoute || _activeRoute != null;

  List<String> get availableMunicipios {
    final List<String> list = _units
        .map((UnidadeApoioModel u) => u.cidade.trim())
        .where((String c) => c.isNotEmpty)
        .toSet()
        .toList()
      ..sort();
    return list;
  }

  /// Unidades filtradas e ordenadas por distância em relação à origem (ou centro do mapa).
  List<MapUnitEntry> get filteredUnits {
    final String term = SupportCatalog.normalize(_searchQuery);
    final LatLng reference = _userOrigin ?? _mapCenter;

    final List<MapUnitEntry> entries = _units
        .where((UnidadeApoioModel u) {
          if (_selectedCategory != null &&
              u.resolvedCategory != _selectedCategory) {
            return false;
          }
          if (_selectedMunicipio != null && u.cidade != _selectedMunicipio) {
            return false;
          }
          if (term.isNotEmpty) {
            final String haystack = SupportCatalog.normalize(
              '${u.nome} ${u.bairro ?? ''} ${u.cidade} ${u.endereco ?? ''}',
            );
            if (!haystack.contains(term)) return false;
          }
          return true;
        })
        .map<MapUnitEntry>(
          (UnidadeApoioModel u) => MapUnitEntry(
            unit: u,
            distanceKm: GeoUtils.distanceKm(
              reference,
              LatLng(u.latitude!, u.longitude!),
            ),
          ),
        )
        .toList()
      ..sort(
        (MapUnitEntry a, MapUnitEntry b) =>
            a.distanceKm.compareTo(b.distanceKm),
      );

    return entries;
  }

  UnidadeApoioModel? findUnitById(String? id) {
    if (id == null) return null;
    for (final UnidadeApoioModel u in _units) {
      if (u.id == id) return u;
    }
    return null;
  }

  Future<void> loadUnits({bool forceRefresh = false}) async {
    _isLoading = true;
    notifyListeners();

    try {
      final SupportNetworkSnapshot snapshot =
          await _networkRepository.fetchNetwork(forceRefresh: forceRefresh);
      _units = snapshot.unidades
          .where((UnidadeApoioModel u) => u.hasCoordinates)
          .toList();
      _isFromCache = snapshot.isFromCache;
      _usingReferenceSeed = false;
      _cachedAt = snapshot.cachedAt;
    } catch (_) {
      // Fallback de emergência com os 8 pontos reais de Pernambuco (migration V4).
      _units = PernambucoReferenceUnits.all;
      _isFromCache = false;
      _usingReferenceSeed = true;
      _cachedAt = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setSearchQuery(String value) {
    _searchQuery = value;
    notifyListeners();
  }

  void selectCategory(String? category) {
    _selectedCategory = _selectedCategory == category ? null : category;
    notifyListeners();
  }

  void selectMunicipio(String? municipio) {
    _selectedMunicipio = municipio;
    notifyListeners();
  }

  void selectUnit(String? unitId) {
    _selectedUnitId = unitId;
    notifyListeners();
  }

  void updateMapCenter(LatLng center) {
    _mapCenter = center;
    if (_userOrigin == null) {
      notifyListeners();
    }
  }

  /// Alterna o modo "Marcar origem no mapa" (entregue em 08/12/2026).
  void togglePickOrigin([bool? forceValue]) {
    _isPickingOrigin = forceValue ?? !_isPickingOrigin;
    if (_isPickingOrigin) {
      _locationStatus =
          'Toque em qualquer lugar do mapa para marcar seu ponto de partida.';
    } else {
      _pendingDestination = null;
    }
    notifyListeners();
  }

  /// Define a origem manualmente no mapa (ou ao mover o pin) e recalcula rota.
  Future<void> setManualOrigin(LatLng point) async {
    final UnidadeApoioModel? pending = _pendingDestination;
    _isPickingOrigin = false;
    _pendingDestination = null;
    _userOrigin = point;
    _originLabel = 'Seu ponto de partida';
    _locationStatus =
        'Ponto de partida marcado no mapa. Você pode tocar em "Marcar origem" para mover.';
    notifyListeners();

    if (pending != null) {
      await routeToUnit(pending);
      return;
    }

    if (_activeRoute != null) {
      final UnidadeApoioModel? currentDest =
          findUnitById(_activeRoute!.destinationId);
      if (currentDest != null) {
        await routeToUnit(currentDest, isNearest: _activeRoute!.isNearest);
        return;
      }
    }

    await routeToNearest();
  }

  /// Obtém GPS atual via `LocationService` (permissão `WhenInUse`).
  Future<LatLng?> locateWithGps({bool forceRefresh = false}) async {
    if (_userOrigin != null && !forceRefresh) {
      return _userOrigin;
    }

    _locationStatus = 'Buscando sua localização…';
    notifyListeners();

    final LocationFetchResult result =
        await _locationService.getCurrentPosition();

    if (result.isGranted) {
      _userOrigin = result.position;
      _originLabel = 'Você está aqui';
      _isPickingOrigin = false;
      _locationStatus = 'Mostrando os postos mais perto de você.';
      notifyListeners();
      return _userOrigin;
    }

    _locationStatus = result.message ??
        'Não foi possível usar o GPS. Toque em "Marcar origem" para escolher no mapa.';
    notifyListeners();
    return null;
  }

  /// Traça rota pelas ruas via OSRM até uma unidade específica.
  Future<void> routeToUnit(
    UnidadeApoioModel unit, {
    bool isNearest = false,
  }) async {
    if (!unit.hasCoordinates) return;

    LatLng? origin = _userOrigin;
    origin ??= await locateWithGps();

    if (origin == null) {
      _pendingDestination = unit;
      _isPickingOrigin = true;
      _locationStatus =
          'Toque no mapa para marcar sua origem e traçar a rota até ${unit.nome}.';
      notifyListeners();
      return;
    }

    final int requestSeq = ++_routeRequestSeq;
    _selectedUnitId = unit.id;
    _isCalculatingRoute = true;
    _calculatingDestinationName = unit.nome;
    _calculatingIsNearest = isNearest;
    notifyListeners();

    final RouteResult result = await _routingService.fetchRoute(
      origin: origin,
      destination: LatLng(unit.latitude!, unit.longitude!),
      mode: _travelMode,
      destinationId: unit.id,
      destinationName: unit.nome,
      isNearest: isNearest,
    );

    if (requestSeq != _routeRequestSeq) {
      return;
    }

    _activeRoute = result;
    _isCalculatingRoute = false;
    notifyListeners();
  }

  /// Encontra o posto mais próximo nos filtros ativos e traça a rota.
  Future<void> routeToNearest({bool forceGps = false}) async {
    final LatLng? origin = await locateWithGps(forceRefresh: forceGps);
    if (origin == null) {
      _isPickingOrigin = true;
      notifyListeners();
      return;
    }

    if (forceGps) {
      _selectedMunicipio = null;
    }

    final List<MapUnitEntry> candidates = filteredUnits;
    if (candidates.isEmpty) {
      _locationStatus = 'Nenhum posto encontrado com os filtros atuais.';
      notifyListeners();
      return;
    }

    await routeToUnit(candidates.first.unit, isNearest: true);
  }

  /// Alterna entre Carro (`driving`) e A pé (`foot`) recalculando a rota ativa.
  Future<void> setTravelMode(TravelMode mode) async {
    if (_travelMode == mode) return;
    _travelMode = mode;
    notifyListeners();

    final String? destId = _activeRoute?.destinationId ?? _selectedUnitId;
    final UnidadeApoioModel? dest = findUnitById(destId);
    if (dest != null && (_activeRoute != null || _isCalculatingRoute)) {
      await routeToUnit(
        dest,
        isNearest: _activeRoute?.isNearest ?? _calculatingIsNearest,
      );
    }
  }

  void clearRoute() {
    _routeRequestSeq += 1;
    _activeRoute = null;
    _isCalculatingRoute = false;
    _calculatingDestinationName = null;
    _calculatingIsNearest = false;
    notifyListeners();
  }
}
