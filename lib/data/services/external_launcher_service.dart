import 'package:url_launcher/url_launcher.dart';

/// Encapsula chamadas nativas seguras (discador, WhatsApp, mapas e sites).
class ExternalLauncherService {
  const ExternalLauncherService();

  /// Abre o discador nativo com o número informado (ex.: `190`, `180`, `188`).
  Future<bool> dialPhone(String rawPhone) async {
    final String digits = rawPhone.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return false;
    final Uri uri = Uri(scheme: 'tel', path: digits);
    return launchUrl(uri);
  }

  /// Abre conversa no WhatsApp com prefixo brasileiro (+55).
  Future<bool> openWhatsApp(String rawPhone) async {
    final String digits = rawPhone.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return false;
    final String withCountry = digits.startsWith('55') ? digits : '55$digits';
    final Uri uri = Uri.parse('https://wa.me/$withCountry');
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  /// Abre rotas no Google Maps com suporte a origem opcional e modo carro/a pé.
  Future<bool> openMapsDirections({
    required double destLat,
    required double destLng,
    double? originLat,
    double? originLng,
    bool walking = false,
  }) async {
    final Map<String, String> params = <String, String>{
      'api': '1',
      'destination': '$destLat,$destLng',
      'travelmode': walking ? 'walking' : 'driving',
    };
    if (originLat != null && originLng != null) {
      params['origin'] = '$originLat,$originLng';
    }
    final Uri uri = Uri.https('www.google.com', '/maps/dir/', params);
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<bool> openWebsite(String rawUrl) async {
    final Uri? uri = Uri.tryParse(rawUrl.trim());
    if (uri == null || !(uri.isScheme('http') || uri.isScheme('https'))) {
      return false;
    }
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}
