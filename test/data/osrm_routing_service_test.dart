import 'dart:convert';
import 'dart:io';

import 'package:elas_por_elas_mobile/data/services/osrm_routing_service.dart';
import 'package:elas_por_elas_mobile/domain/models/route_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:latlong2/latlong.dart';

void main() {
  const LatLng origin = LatLng(-8.0500, -34.8800);
  const LatLng dest = LatLng(-8.0597, -34.8893);

  group('OsrmRoutingService', () {
    test('retorna rota pelas ruas (driving) quando OSRM primário responde 200',
        () async {
      final MockClient mockHttp = MockClient((http.Request request) async {
        expect(request.url.host, 'router.project-osrm.org');
        return http.Response(
          jsonEncode(<String, dynamic>{
            'routes': <Map<String, dynamic>>[
              <String, dynamic>{
                'distance': 1850.0,
                'duration': 360.0,
                'geometry': <String, dynamic>{
                  'coordinates': <List<double>>[
                    <double>[-34.8800, -8.0500],
                    <double>[-34.8850, -8.0550],
                    <double>[-34.8893, -8.0597],
                  ],
                },
              },
            ],
          }),
          200,
        );
      });

      final OsrmRoutingService service =
          OsrmRoutingService(httpClient: mockHttp);

      final RouteResult result = await service.fetchRoute(
        origin: origin,
        destination: dest,
        mode: TravelMode.driving,
        destinationId: 'u-1',
        destinationName: 'Clarice Lispector',
      );

      expect(result.byStreets, isTrue);
      expect(result.points, hasLength(3));
      expect(result.distanceMeters, 1850.0);
      expect(result.durationSeconds, 360.0);
    });

    test('usa servidor de fallback e estima tempo a pé (distancia / 1.25)',
        () async {
      int calls = 0;
      final MockClient mockHttp = MockClient((http.Request request) async {
        calls += 1;
        if (calls == 1) {
          // Simula falha no servidor primário routed-foot
          return http.Response('Service Unavailable', 503);
        }
        // Fallback no router.project-osrm.org
        return http.Response(
          jsonEncode(<String, dynamic>{
            'routes': <Map<String, dynamic>>[
              <String, dynamic>{
                'distance': 1250.0,
                'duration': 180.0, // tempo de carro (deve ser reestimado)
                'geometry': <String, dynamic>{
                  'coordinates': <List<double>>[
                    <double>[-34.8800, -8.0500],
                    <double>[-34.8893, -8.0597],
                  ],
                },
              },
            ],
          }),
          200,
        );
      });

      final OsrmRoutingService service =
          OsrmRoutingService(httpClient: mockHttp);

      final RouteResult result = await service.fetchRoute(
        origin: origin,
        destination: dest,
        mode: TravelMode.foot,
        destinationId: 'u-1',
        destinationName: 'Clarice Lispector',
      );

      expect(calls, 2);
      expect(result.byStreets, isTrue);
      expect(result.durationSeconds, closeTo(1000.0, 0.01));
    });

    test('retorna linha reta (byStreets = false) quando todos os servidores falham',
        () async {
      final MockClient mockHttp = MockClient((http.Request request) async {
        throw const SocketException('Sem conexão');
      });

      final OsrmRoutingService service =
          OsrmRoutingService(httpClient: mockHttp);

      final RouteResult result = await service.fetchRoute(
        origin: origin,
        destination: dest,
        mode: TravelMode.driving,
        destinationId: 'u-1',
        destinationName: 'Clarice Lispector',
      );

      expect(result.byStreets, isFalse);
      expect(result.points, <LatLng>[origin, dest]);
      expect(result.distanceMeters, greaterThan(1000));
    });
  });
}
