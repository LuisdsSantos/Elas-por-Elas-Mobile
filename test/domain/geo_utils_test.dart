import 'package:elas_por_elas_mobile/domain/use_cases/geo_utils.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';

void main() {
  group('GeoUtils', () {
    test('calcula distância Haversine aproximada entre Recife e Olinda', () {
      const LatLng deamRecife = LatLng(-8.0482, -34.8786);
      const LatLng ceamOlinda = LatLng(-7.9971, -34.8414);

      final double km = GeoUtils.distanceKm(deamRecife, ceamOlinda);
      expect(km, greaterThan(6.0));
      expect(km, lessThan(8.0));
    });

    test('formata metros, quilômetros e durações em português', () {
      expect(GeoUtils.formatKm(0.45), '450 m');
      expect(GeoUtils.formatKm(2.34), '2,3 km');
      expect(GeoUtils.formatMeters(1500), '1,5 km');

      expect(GeoUtils.formatDuration(20), '~1 min');
      expect(GeoUtils.formatDuration(900), '~15 min');
      expect(GeoUtils.formatDuration(3600), '~1h');
      expect(GeoUtils.formatDuration(4500), '~1h 15 min');
    });
  });
}
