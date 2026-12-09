import 'package:latlong2/latlong.dart';

/// Modos de deslocamento suportados no traçado de rotas OSRM.
enum TravelMode {
  driving('de carro'),
  foot('a pé');

  const TravelMode(this.label);

  final String label;
}

/// Resultado do cálculo de rota entre origem e unidade de apoio.
class RouteResult {
  const RouteResult({
    required this.points,
    required this.distanceMeters,
    required this.durationSeconds,
    required this.byStreets,
    required this.mode,
    required this.destinationId,
    required this.destinationName,
    required this.destinationLatLng,
    required this.isNearest,
  });

  final List<LatLng> points;
  final double distanceMeters;
  final double durationSeconds;
  final bool byStreets;
  final TravelMode mode;
  final String destinationId;
  final String destinationName;
  final LatLng destinationLatLng;
  final bool isNearest;
}
