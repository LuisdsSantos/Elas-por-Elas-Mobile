import 'package:flutter/foundation.dart';

import '../../domain/models/user_role.dart';
import '../../domain/models/user_session.dart';
import '../services/session_storage.dart';

/// Fonte única de verdade da sessão autenticada na aplicação.
class SessionRepository extends ChangeNotifier {
  SessionRepository({required SessionStorage storage}) : _storage = storage;

  final SessionStorage _storage;

  UserSession? _session;
  bool _initialized = false;
  String? _sessionNotice;

  bool get isInitialized => _initialized;

  UserSession? get session {
    if (_session != null && _session!.isExpired()) {
      _session = null;
      _storage.clearAll();
    }
    return _session;
  }

  bool get isAuthenticated => session != null;

  UserAccount? get currentUser => session?.user;

  UserRole? get currentRole => session?.user.role;

  String? get token => session?.token;

  String? get sessionNotice => _sessionNotice;

  /// Restaura a sessão criptografada na inicialização do app.
  Future<void> restore() async {
    _session = await _storage.readSession();
    _initialized = true;
    notifyListeners();
  }

  /// Salva nova sessão após login ou cadastro.
  Future<void> saveSession(UserSession session) async {
    _session = session;
    _sessionNotice = null;
    await _storage.writeSession(session);
    notifyListeners();
  }

  /// Limpa imediatamente a sessão em memória e no armazenamento seguro.
  Future<void> clearSession({String? notice}) async {
    _session = null;
    _sessionNotice = notice;
    await _storage.clearAll();
    notifyListeners();
  }

  void consumeNotice() {
    if (_sessionNotice != null) {
      _sessionNotice = null;
      notifyListeners();
    }
  }
}
