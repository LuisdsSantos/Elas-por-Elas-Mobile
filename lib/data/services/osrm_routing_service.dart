import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

import '../../core/config/app_config.dart';
import '../../domain/models/route_models.dart';
import '../../domain/use_cases/geo_utils.dart';

/// Serviço de roteamento pelas ruas via OSRM público, replicando exatamente
/// a estratégia de fallback do `consultarOsrm` entregue em 08/12/2026 (`mapa.js`).
class OsrmRoutingService {
  OsrmRoutingService({
    http.Client? httpClient,
    Duration? timeout,
  })  : _httpClient = httpClient ?? http.Client(),
        _timeout = timeout ?? AppConfig.osrmTimeout;

  final http.Client _httpClient;
  final Duration _timeout;

  /// Velocidade média de caminhada usada no fallback a pé (~4,5 km/h = 1,25 m/s).
  static const double walkingMetersPerSecond = 1.25;

  /// Calcula rota pelas ruas entre [origin] e [destination].
  ///
  /// Se todos os servidores OSRM falharem ou estiverem sem internet, devolve
  /// um `RouteResult` em linha reta (`byStreets: false`) com distância Haversine.
  Future<RouteResult> fetchRoute({
    required LatLng origin,
    required LatLng destination,
    required TravelMode mode,
    required String destinationId,
    required String destinationName,
    bool isNearest = false,
  }) async {
    final String coords =
        '${origin.longitude},${origin.latitude};${destination.longitude},${destination.latitude}';

    final List<_OsrmEndpoint> endpoints = mode == TravelMode.foot
        ? <_OsrmEndpoint>[
            _OsrmEndpoint(
              url:
                  'https://routing.openstreetmap.de/routed-foot/route/v1/foot/$coords?overview=full&geometries=geojson',
              estimateWalkingDuration: false,
            ),
            _OsrmEndpoint(
              url:
                  'https://router.project-osrm.org/route/v1/driving/$coords?overview=full&geometries=geojson',
              estimateWalkingDuration: true,
            ),
          ]
        : <_OsrmEndpoint>[
            _OsrmEndpoint(
              url:
                  'https://router.project-osrm.org/route/v1/driving/$coords?overview=full&geometries=geojson',
              estimateWalkingDuration: false,
            ),
            _OsrmEndpoint(
              url:
                  'https://routing.openstreetmap.de/routed-car/route/v1/driving/$coords?overview=full&geometries=geojson',
              estimateWalkingDuration: false,
            ),
          ];

    for (final _OsrmEndpoint endpoint in endpoints) {
      try {
        final http.Response response = await _httpClient
            .get(Uri.parse(endpoint.url))
            .timeout(_timeout);

        if (response.statusCode != 200) continue;

        final dynamic decoded = jsonDecode(response.body);
        if (decoded is! Map<String, dynamic>) continue;

        final dynamic routes = decoded['routes'];
        if (routes is! List<dynamic> || routes.isEmpty) continue;

        final Map<String, dynamic> route =
            routes.first as Map<String, dynamic>;
        final Map<String, dynamic>? geometry =
            route['geometry'] as Map<String, dynamic>?;
        final List<dynamic>? rawCoords =
            geometry?['coordinates'] as List<dynamic>?;
        if (rawCoords == null || rawCoords.isEmpty) continue;

        final List<LatLng> points = rawCoords
            .cast<List<dynamic>>()
            .map<LatLng>(
              (List<dynamic> pair) => LatLng(
                (pair[1] as num).toDouble(),
                (pair[0] as num).toDouble(),
              ),
            )
            .toList();

        final double distance = (route['distance'] as num).toDouble();
        final double duration = endpoint.estimateWalkingDuration
            ? distance / walkingMetersPerSecond
            : (route['duration'] as num).toDouble();

        return RouteResult(
          points: points,
          distanceMeters: distance,
          durationSeconds: duration,
          byStreets: true,
          mode: mode,
          destinationId: destinationId,
          destinationName: destinationName,
          destinationLatLng: destination,
          isNearest: isNearest,
        );
      } catch (_) {
        // Tenta o próximo servidor OSRM de fallback.
      }
    }

    // Fallback final: linha reta Haversine
    final double straightKm = GeoUtils.distanceKm(origin, destination);
    final double straightMeters = straightKm * 1000.0;
    return RouteResult(
      points: <LatLng>[origin, destination],
      distanceMeters: straightMeters,
      durationSeconds: straightMeters / walkingMetersPerSecond,
      byStreets: false,
      mode: mode,
      destinationId: destinationId,
      destinationName: destinationName,
      destinationLatLng: destination,
      isNearest: isNearest,
    );
  }

  void dispose() {
    _httpClient.close();
  }
}

class _OsrmEndpoint {
  const _OsrmEndpoint({
    required this.url,
    required this.estimateWalkingDuration,
  });

  final String url;
  final bool estimateWalkingDuration;
}
