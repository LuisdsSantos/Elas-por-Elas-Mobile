import 'dart:math' as math;

import 'package:latlong2/latlong.dart';

/// Utilitários geográficos e de formatação de distâncias/tempos,
/// mantendo paridade exata com `js/mapa.js`.
class GeoUtils {
  const GeoUtils._();

  /// Centro padrão de Pernambuco (Recife) usado na abertura do mapa.
  static const LatLng recifeCenter = LatLng(-8.0476, -34.8770);

  /// Distância em quilômetros entre dois pontos via fórmula de Haversine.
  static double distanceKm(LatLng from, LatLng to) {
    const double earthRadiusKm = 6371.0;
    final double dLat = _toRad(to.latitude - from.latitude);
    final double dLng = _toRad(to.longitude - from.longitude);
    final double sinLat = math.sin(dLat / 2);
    final double sinLng = math.sin(dLng / 2);
    final double a = (sinLat * sinLat) +
        math.cos(_toRad(from.latitude)) *
            math.cos(_toRad(to.latitude)) *
            (sinLng * sinLng);
    final double c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return earthRadiusKm * c;
  }

  static double _toRad(double degrees) => degrees * math.pi / 180.0;

  static String formatKm(double km) {
    if (km < 1.0) {
      return '${(km * 1000).round()} m';
    }
    return '${km.toStringAsFixed(1).replaceAll('.', ',')} km';
  }

  static String formatMeters(double meters) => formatKm(meters / 1000.0);

  static String formatDuration(double seconds) {
    final int minutes = math.max(1, (seconds / 60.0).round());
    if (minutes < 60) {
      return '~$minutes min';
    }
    final int hours = minutes ~/ 60;
    final int remainder = minutes % 60;
    return remainder > 0 ? '~${hours}h $remainder min' : '~${hours}h';
  }
}
