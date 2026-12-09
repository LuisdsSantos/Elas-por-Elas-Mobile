import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../../data/models/community_models.dart';
import '../../../../data/repositories/community_repository.dart';
import '../../../../data/services/api_exception.dart';
import '../../../../domain/services/community_safety_guard.dart';

/// Estado de entrega de ação na Roda de Conversa para feedback transparente à usuária.
enum CommunityBannerSeverity { info, warning, error, success }

/// ViewModel MVVM da Roda de Conversa Anônima (US-10.1 e US-10.2).
///
/// Distingue explicitamente:
/// - **Modo conectado confirmado** (com polling automático a cada 4s para sincronização entre clientes),
/// - **Falha de entrega / servidor indisponível** (sem mascarar falha como sucesso local),
/// - **Modo de demonstração** (`--dart-define=MOCK_MODE=true`).
class CommunityViewModel extends ChangeNotifier {
  CommunityViewModel({
    required CommunityRepository repository,
    Duration pollInterval = const Duration(seconds: 4),
    bool enablePolling = true,
  })  : _repository = repository,
        _pollInterval = pollInterval,
        _enablePolling = enablePolling;

  final CommunityRepository _repository;
  final Duration _pollInterval;
  final bool _enablePolling;

  Timer? _pollTimer;
  bool _disposed = false;
  bool _fetchInProgress = false;
  String? _nickname;
  bool _rulesAccepted = false;
  String _activeRoomSlug = 'acolhimento';
  List<CommunityRoomModel> _rooms = <CommunityRoomModel>[];
  final Set<String> _myMessageIds = <String>{};
  final Set<String> _supportedMessageIds = <String>{};
  final Set<String> _hiddenMessageIds = <String>{};

  bool _isLoading = false;
  bool _isSending = false;
  String? _loadError;
  String? _bannerMessage;
  CommunityBannerSeverity _bannerSeverity = CommunityBannerSeverity.warning;
  CommunityRiskSignal? _activeRiskSignal;

  String? get nickname => _nickname;
  bool get hasJoined => _nickname != null && _rulesAccepted;
  bool get rulesAccepted => _rulesAccepted;
  String get activeRoomSlug => _activeRoomSlug;
  List<CommunityRoomModel> get rooms =>
      List<CommunityRoomModel>.unmodifiable(_rooms);
  bool get isLoading => _isLoading;
  bool get isSending => _isSending;
  String? get loadError => _loadError;
  String? get bannerMessage => _bannerMessage;
  CommunityBannerSeverity get bannerSeverity => _bannerSeverity;
  CommunityRiskSignal? get activeRiskSignal => _activeRiskSignal;
  bool get isDemoMode => _repository.isDemoMode;

  CommunityRoomModel? get activeRoom {
    for (final CommunityRoomModel room in _rooms) {
      if (room.slug == _activeRoomSlug) return room;
    }
    return _rooms.isNotEmpty ? _rooms.first : null;
  }

  bool isSupported(String messageId) =>
      _supportedMessageIds.contains(messageId);
  bool isHidden(String messageId) => _hiddenMessageIds.contains(messageId);

  void setRulesAccepted(bool value) {
    _rulesAccepted = value;
    notifyListeners();
  }

  /// Valida e conclui entrada anônima na Roda (US-10.1).
  Future<String?> join({
    required String rawNickname,
    required bool acceptedRules,
  }) async {
    final String? nickError =
        CommunitySafetyGuard.validateNickname(rawNickname);
    if (nickError != null) return nickError;
    if (!acceptedRules) {
      return 'Para entrar, confirme que leu os combinados.';
    }

    _nickname = rawNickname.trim();
    _rulesAccepted = true;
    notifyListeners();
    await loadRooms();
    _startPollingIfNeeded();
    return null;
  }

  void _startPollingIfNeeded() {
    if (_disposed || !_enablePolling || isDemoMode || _pollTimer != null) {
      return;
    }
    _pollTimer = Timer.periodic(_pollInterval, (_) {
      loadRooms(silent: true);
    });
  }

  Future<void> loadRooms({bool silent = false}) async {
    if (_disposed || _fetchInProgress) return;
    _fetchInProgress = true;
    if (!silent) {
      _isLoading = true;
      _loadError = null;
      if (!_disposed) notifyListeners();
    }

    try {
      final List<CommunityRoomModel> fetched = await _repository.fetchRooms();
      if (_disposed) return;
      _rooms = fetched
          .map<CommunityRoomModel>(
            (CommunityRoomModel r) => r.copyWith(
              messages: r.messages
                  .map<CommunityMessageModel>(
                    (CommunityMessageModel m) => _myMessageIds.contains(m.id)
                        ? m.copyWith(isMine: true)
                        : m,
                  )
                  .toList(),
            ),
          )
          .toList();
      _loadError = null;
      if (_rooms.isNotEmpty &&
          !_rooms.any((CommunityRoomModel r) => r.slug == _activeRoomSlug)) {
        _activeRoomSlug = _rooms.first.slug;
      }
    } on ApiException catch (e) {
      if (!silent) {
        _loadError = e.displayMessage;
      }
    } catch (_) {
      if (!silent) {
        _loadError =
            'Servidor indisponível. Não foi possível carregar as rodas.';
      }
    } finally {
      _fetchInProgress = false;
      if (!silent) {
        _isLoading = false;
      }
      if (!_disposed) notifyListeners();
    }
  }

  void selectRoom(String slug) {
    if (_activeRoomSlug == slug) return;
    _activeRoomSlug = slug;
    _bannerMessage = null;
    _activeRiskSignal = null;
    notifyListeners();
  }

  void clearBanner() {
    _bannerMessage = null;
    _activeRiskSignal = null;
    notifyListeners();
  }

  /// Envia mensagem com proteção anti-PII, confirmação real da API e detecção 190/188 (US-10.2).
  Future<bool> sendMessage(String rawText) async {
    if (!hasJoined || _isSending) return false;

    final String? validationError =
        CommunitySafetyGuard.validateMessage(rawText);
    if (validationError != null) {
      _bannerMessage = validationError;
      _bannerSeverity = CommunityBannerSeverity.warning;
      _activeRiskSignal = null;
      if (!_disposed) notifyListeners();
      return false;
    }

    _isSending = true;
    _bannerMessage = null;
    _activeRiskSignal = null;
    notifyListeners();

    try {
      final CommunitySendResult result = await _repository.sendMessage(
        roomSlug: _activeRoomSlug,
        nickname: _nickname!,
        text: rawText.trim(),
      );

      if (_disposed) return false;
      _myMessageIds.add(result.message.id);
      _rooms = _rooms.map<CommunityRoomModel>((CommunityRoomModel r) {
        if (r.slug != result.message.roomSlug) return r;
        final Map<String, CommunityMessageModel> updated = {
          for (final CommunityMessageModel message in r.messages)
            message.id: message,
          result.message.id: result.message,
          if (result.autoReply case final reply?) reply.id: reply,
        };
        return r.copyWith(messages: updated.values.toList());
      }).toList();

      if (result.riskSignal == CommunityRiskSignal.perigoAgora) {
        _activeRiskSignal = CommunityRiskSignal.perigoAgora;
        _bannerSeverity = CommunityBannerSeverity.error;
        _bannerMessage =
            'Se você está em perigo agora, ligue 190. Se puder, use a Saída Rápida no topo da tela.';
      } else if (result.riskSignal == CommunityRiskSignal.riscoVida) {
        _activeRiskSignal = CommunityRiskSignal.riscoVida;
        _bannerSeverity = CommunityBannerSeverity.error;
        _bannerMessage =
            'Você não precisa passar por isso sozinha. Ligue 188 (CVV), 24h e gratuito. Em perigo, ligue 190.';
      } else {
        _bannerSeverity = CommunityBannerSeverity.success;
        _bannerMessage = isDemoMode
            ? 'Mensagem exibida no modo de demonstração.'
            : 'Mensagem enviada e confirmada na roda.';
      }
      return true;
    } on ApiException catch (e) {
      _bannerSeverity = CommunityBannerSeverity.error;
      _bannerMessage = 'Mensagem não enviada: ${e.displayMessage}';
      return false;
    } catch (_) {
      _bannerSeverity = CommunityBannerSeverity.error;
      _bannerMessage =
          'Mensagem não enviada. Verifique sua conexão e tente novamente.';
      return false;
    } finally {
      _isSending = false;
      if (!_disposed) notifyListeners();
    }
  }

  Future<bool> toggleSupport(CommunityMessageModel message) async {
    if (_supportedMessageIds.contains(message.id)) return true;
    try {
      await _repository.supportMessage(message.id);
      _supportedMessageIds.add(message.id);
      _rooms = _rooms.map<CommunityRoomModel>((CommunityRoomModel r) {
        if (r.slug != message.roomSlug) return r;
        return r.copyWith(
          messages: r.messages
              .map<CommunityMessageModel>(
                (CommunityMessageModel m) => m.id == message.id
                    ? m.copyWith(supportsCount: m.supportsCount + 1)
                    : m,
              )
              .toList(),
        );
      }).toList();
      if (!_disposed) notifyListeners();
      return true;
    } on ApiException catch (e) {
      _bannerSeverity = CommunityBannerSeverity.error;
      _bannerMessage =
          'Não foi possível registrar seu apoio: ${e.displayMessage}';
      if (!_disposed) notifyListeners();
      return false;
    } catch (_) {
      _bannerSeverity = CommunityBannerSeverity.error;
      _bannerMessage = 'Não foi possível registrar seu apoio agora.';
      if (!_disposed) notifyListeners();
      return false;
    }
  }

  Future<bool> reportMessage(
    CommunityMessageModel message,
    String reason,
  ) async {
    try {
      await _repository.reportMessage(message: message, reason: reason);
      _hiddenMessageIds.add(message.id);
      _bannerSeverity = CommunityBannerSeverity.success;
      _bannerMessage = isDemoMode
          ? 'Denúncia registrada no modo de demonstração.'
          : 'Denúncia enviada à moderação e mensagem ocultada para você.';
      if (!_disposed) notifyListeners();
      return true;
    } on ApiException catch (e) {
      _bannerSeverity = CommunityBannerSeverity.error;
      _bannerMessage = 'Denúncia não enviada: ${e.displayMessage}';
      if (!_disposed) notifyListeners();
      return false;
    } catch (_) {
      _bannerSeverity = CommunityBannerSeverity.error;
      _bannerMessage =
          'Denúncia não enviada. Verifique sua conexão e tente novamente.';
      if (!_disposed) notifyListeners();
      return false;
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _pollTimer?.cancel();
    super.dispose();
  }
}
