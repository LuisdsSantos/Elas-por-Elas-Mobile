import 'dart:convert';
import 'dart:io';

import 'package:elas_por_elas_mobile/data/repositories/support_network_repository.dart';
import 'package:elas_por_elas_mobile/data/services/api_client.dart';
import 'package:elas_por_elas_mobile/data/services/local_cache_service.dart';
import 'package:elas_por_elas_mobile/data/services/location_service.dart';
import 'package:elas_por_elas_mobile/data/services/osrm_routing_service.dart';
import 'package:elas_por_elas_mobile/domain/models/route_models.dart';
import 'package:elas_por_elas_mobile/ui/features/map/view_models/map_view_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:latlong2/latlong.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeLocationService implements LocationService {
  _FakeLocationService(this.result);

  LocationFetchResult result;

  @override
  Future<LocationFetchResult> getCurrentPosition() async => result;
}

void main() {
  group('MapViewModel (EP-05)', () {
    Future<MapViewModel> createViewModel({
      required LocationFetchResult locationResult,
    }) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final LocalCacheService cache = LocalCacheService(prefs);

      // Simula API offline para testar fallback automático dos 8 pontos da migration V4
      final ApiClient offlineApi = ApiClient(
        baseUrl: 'http://localhost:8080/api/v1',
        tokenProvider: () => null,
        httpClient: MockClient((_) async => throw const SocketException('off')),
      );

      final OsrmRoutingService mockOsrm = OsrmRoutingService(
        httpClient: MockClient((http.Request request) async {
          return http.Response(
            jsonEncode(<String, dynamic>{
              'routes': <Map<String, dynamic>>[
                <String, dynamic>{
                  'distance': 1420.0,
                  'duration': 240.0,
                  'geometry': <String, dynamic>{
                    'coordinates': <List<double>>[
                      <double>[-34.8800, -8.0500],
                      <double>[-34.8786, -8.0482],
                    ],
                  },
                },
              ],
            }),
            200,
          );
        }),
      );

      final MapViewModel vm = MapViewModel(
        networkRepository: SupportNetworkRepository(
          apiClient: offlineApi,
          cacheService: cache,
        ),
        routingService: mockOsrm,
        locationService: _FakeLocationService(locationResult),
      );

      await vm.loadUnits();
      return vm;
    }

    test('carrega os 8 pontos de referência V4, filtra por categoria e traça rota até o mais próximo',
        () async {
      final MapViewModel vm = await createViewModel(
        locationResult: const LocationFetchResult(
          status: LocationOutcomeStatus.granted,
          position: LatLng(-8.0480, -34.8780), // ao lado da DEAM Santo Amaro
        ),
      );

      expect(vm.usingReferenceSeed, isTrue);
      expect(vm.filteredUnits, hasLength(8));

      await vm.routeToNearest();
      expect(vm.activeRoute, isNotNull);
      expect(vm.activeRoute!.isNearest, isTrue);
      expect(vm.activeRoute!.destinationName, contains('DEAM Santo Amaro'));
      expect(vm.activeRoute!.mode, TravelMode.driving);

      // Alternar para A pé recalcula a rota mantendo o mesmo destino
      await vm.setTravelMode(TravelMode.foot);
      expect(vm.travelMode, TravelMode.foot);
      expect(vm.activeRoute!.mode, TravelMode.foot);

      // Filtro por categoria DELEGACIA mantém apenas as 2 delegacias
      vm.selectCategory('DELEGACIA');
      expect(vm.filteredUnits, hasLength(2));
    });

    test('quando GPS é negado, permite marcar origem no mapa e traçar rota',
        () async {
      final MapViewModel vm = await createViewModel(
        locationResult: const LocationFetchResult(
          status: LocationOutcomeStatus.denied,
          message: 'Permissão negada',
        ),
      );

      // Tenta traçar rota para Caruaru sem GPS -> entra em modo picking origin
      final targetCaruaru = vm.filteredUnits
          .firstWhere((e) => e.unit.cidade == 'Caruaru')
          .unit;
      await vm.routeToUnit(targetCaruaru);
      expect(vm.isPickingOrigin, isTrue);
      expect(vm.activeRoute, isNull);

      // Usuária toca no mapa marcando origem manual -> traça rota pendente automaticamente
      await vm.setManualOrigin(const LatLng(-8.2800, -35.9700));
      expect(vm.isPickingOrigin, isFalse);
      expect(vm.userOrigin, const LatLng(-8.2800, -35.9700));
      expect(vm.activeRoute, isNotNull);
      expect(vm.activeRoute!.destinationId, targetCaruaru.id);

      vm.clearRoute();
      expect(vm.activeRoute, isNull);
    });
  });
}
