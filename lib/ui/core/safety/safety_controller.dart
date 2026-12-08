import 'package:flutter/foundation.dart';

import '../../../data/repositories/session_repository.dart';
import '../../../data/services/local_cache_service.dart';

/// Controla os mecanismos de segurança física e privacidade do aplicativo:
/// - Saída Rápida (limpeza imediata de sessão + ativação da tela camuflada).
/// - Privacy Shield (proteção visual na tela de aplicativos recentes).
class SafetyController extends ChangeNotifier {
  SafetyController({
    required SessionRepository sessionRepository,
    LocalCacheService? cacheService,
    VoidCallback? onQuickExitMemoryCleanup,
  })  : _sessionRepository = sessionRepository,
        _cacheService = cacheService,
        _onQuickExitMemoryCleanup = onQuickExitMemoryCleanup,
        _privacyShieldEnabled = cacheService?.privacyShieldEnabled ?? true;

  final SessionRepository _sessionRepository;
  final LocalCacheService? _cacheService;
  final VoidCallback? _onQuickExitMemoryCleanup;

  bool _isCamouflaged = false;
  bool _privacyShieldEnabled;

  bool get isCamouflaged => _isCamouflaged;
  bool get privacyShieldEnabled => _privacyShieldEnabled;

  /// Aciona a Saída Rápida:
  /// 1. Ativa imediatamente a tela camuflada para resposta instantânea na UI.
  /// 2. Limpa a sessão autenticada (memória e Secure Storage).
  /// 3. Executa limpeza adicional de estados sensíveis em memória.
  Future<void> triggerQuickExit() async {
    _isCamouflaged = true;
    notifyListeners();

    _onQuickExitMemoryCleanup?.call();
    await _sessionRepository.clearSession();
  }

  /// Sai da tela camuflada (acionado apenas por gesto discreto na calculadora).
  void exitCamouflage() {
    if (!_isCamouflaged) return;
    _isCamouflaged = false;
    notifyListeners();
  }

  Future<void> setPrivacyShieldEnabled(bool enabled) async {
    _privacyShieldEnabled = enabled;
    notifyListeners();
    await _cacheService?.setPrivacyShieldEnabled(enabled);
  }
}
