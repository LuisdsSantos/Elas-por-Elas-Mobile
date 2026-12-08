import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../domain/models/user_session.dart';

/// Contrato de persistência segura da sessão autenticada.
abstract class SessionStorage {
  Future<UserSession?> readSession();
  Future<void> writeSession(UserSession session);
  Future<void> clearAll();
}

/// Implementação criptografada usando Keychain (iOS) e Keystore (Android).
class SecureSessionStorage implements SessionStorage {
  SecureSessionStorage({FlutterSecureStorage? storage})
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(encryptedSharedPreferences: true),
              iOptions: IOSOptions(
                accessibility: KeychainAccessibility.first_unlock_this_device,
              ),
            );

  static const String _sessionKey = 'elas.sessao.v1';
  final FlutterSecureStorage _storage;

  @override
  Future<UserSession?> readSession() async {
    try {
      final String? raw = await _storage.read(key: _sessionKey);
      if (raw == null || raw.isEmpty) return null;
      final Map<String, dynamic> map = jsonDecode(raw) as Map<String, dynamic>;
      final UserSession session = UserSession.fromJson(map);
      if (session.isExpired()) {
        await clearAll();
        return null;
      }
      return session;
    } catch (_) {
      await clearAll();
      return null;
    }
  }

  @override
  Future<void> writeSession(UserSession session) async {
    await _storage.write(
      key: _sessionKey,
      value: jsonEncode(session.toJson()),
    );
  }

  @override
  Future<void> clearAll() async {
    try {
      await _storage.delete(key: _sessionKey);
    } catch (_) {
      // Falha silenciosa para nunca travar a Saída Rápida.
    }
  }
}

/// Implementação em memória para testes unitários e de widgets.
class InMemorySessionStorage implements SessionStorage {
  UserSession? _session;

  @override
  Future<UserSession?> readSession() async {
    if (_session == null || _session!.isExpired()) {
      _session = null;
      return null;
    }
    return _session;
  }

  @override
  Future<void> writeSession(UserSession session) async {
    _session = session;
  }

  @override
  Future<void> clearAll() async {
    _session = null;
  }
}
