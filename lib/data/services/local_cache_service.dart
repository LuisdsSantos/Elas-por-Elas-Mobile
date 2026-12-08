import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/profissional_model.dart';
import '../models/unidade_apoio_model.dart';

/// Snapshot de cache offline da rede de apoio pública.
class CachedSupportNetwork {
  const CachedSupportNetwork({
    required this.unidades,
    required this.profissionais,
    required this.cachedAt,
  });

  final List<UnidadeApoioModel> unidades;
  final List<ProfissionalModel> profissionais;
  final DateTime cachedAt;
}

/// Serviço leve de cache local e preferências não sensíveis (`SharedPreferences`).
class LocalCacheService {
  LocalCacheService(this._prefs);

  static const String _keyUnidades = 'cache.unidades.v1';
  static const String _keyProfissionais = 'cache.profissionais.v1';
  static const String _keyCachedAt = 'cache.rede_apoio.updated_at';
  static const String _keyOnboardingDone = 'prefs.onboarding_done';
  static const String _keyPrivacyShield = 'prefs.privacy_shield_enabled';

  final SharedPreferences _prefs;

  bool get onboardingCompleted => _prefs.getBool(_keyOnboardingDone) ?? false;

  Future<void> setOnboardingCompleted(bool value) async {
    await _prefs.setBool(_keyOnboardingDone, value);
  }

  bool get privacyShieldEnabled => _prefs.getBool(_keyPrivacyShield) ?? true;

  Future<void> setPrivacyShieldEnabled(bool value) async {
    await _prefs.setBool(_keyPrivacyShield, value);
  }

  Future<void> saveSupportNetwork({
    required List<UnidadeApoioModel> unidades,
    required List<ProfissionalModel> profissionais,
    DateTime? timestamp,
  }) async {
    final DateTime now = timestamp ?? DateTime.now();
    await Future.wait<bool>(<Future<bool>>[
      _prefs.setString(
        _keyUnidades,
        jsonEncode(unidades.map((u) => u.toJson()).toList()),
      ),
      _prefs.setString(
        _keyProfissionais,
        jsonEncode(profissionais.map((p) => p.toJson()).toList()),
      ),
      _prefs.setString(_keyCachedAt, now.toIso8601String()),
    ]);
  }

  CachedSupportNetwork? readSupportNetwork() {
    final String? rawUnits = _prefs.getString(_keyUnidades);
    final String? rawProfessionals = _prefs.getString(_keyProfissionais);
    final String? rawTimestamp = _prefs.getString(_keyCachedAt);

    if (rawUnits == null || rawProfessionals == null || rawTimestamp == null) {
      return null;
    }

    try {
      final List<dynamic> decodedUnits = jsonDecode(rawUnits) as List<dynamic>;
      final List<dynamic> decodedProfessionals =
          jsonDecode(rawProfessionals) as List<dynamic>;
      final DateTime? updatedAt = DateTime.tryParse(rawTimestamp);
      if (updatedAt == null) return null;

      return CachedSupportNetwork(
        unidades: decodedUnits
            .cast<Map<String, dynamic>>()
            .map(UnidadeApoioModel.fromJson)
            .toList(),
        profissionais: decodedProfessionals
            .cast<Map<String, dynamic>>()
            .map(ProfissionalModel.fromJson)
            .toList(),
        cachedAt: updatedAt,
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> clearSupportNetworkCache() async {
    await Future.wait<bool>(<Future<bool>>[
      _prefs.remove(_keyUnidades),
      _prefs.remove(_keyProfissionais),
      _prefs.remove(_keyCachedAt),
    ]);
  }
}
