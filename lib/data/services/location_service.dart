import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

enum LocationOutcomeStatus { granted, denied, serviceDisabled, error }

class LocationFetchResult {
  const LocationFetchResult({
    required this.status,
    this.position,
    this.message,
  });

  final LocationOutcomeStatus status;
  final LatLng? position;
  final String? message;

  bool get isGranted =>
      status == LocationOutcomeStatus.granted && position != null;
}

/// Contrato de obtenção de localização GPS apenas durante o uso (`WhenInUse`).
abstract class LocationService {
  Future<LocationFetchResult> getCurrentPosition();
}

/// Implementação nativa usando `geolocator`.
class GeolocatorLocationService implements LocationService {
  const GeolocatorLocationService();

  @override
  Future<LocationFetchResult> getCurrentPosition() async {
    try {
      final bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return const LocationFetchResult(
          status: LocationOutcomeStatus.serviceDisabled,
          message:
              'GPS desativado. Toque em "Marcar origem" para escolher sua partida no mapa.',
        );
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return const LocationFetchResult(
          status: LocationOutcomeStatus.denied,
          message:
              'Permissão de GPS não concedida. Use "Marcar origem" para escolher no mapa.',
        );
      }

      final Position pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 10),
        ),
      );

      return LocationFetchResult(
        status: LocationOutcomeStatus.granted,
        position: LatLng(pos.latitude, pos.longitude),
      );
    } catch (_) {
      return const LocationFetchResult(
        status: LocationOutcomeStatus.error,
        message:
            'Não foi possível obter o GPS agora. Use "Marcar origem" para escolher no mapa.',
      );
    }
  }
}
