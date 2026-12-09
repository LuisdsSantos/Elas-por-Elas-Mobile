import 'package:flutter/foundation.dart';

import '../../../../data/models/community_models.dart';
import '../../../../data/repositories/community_repository.dart';
import '../../../../domain/services/community_safety_guard.dart';

/// ViewModel MVVM da Roda de Conversa Anônima (US-10.1 e US-10.2).
class CommunityViewModel extends ChangeNotifier {
  CommunityViewModel({required CommunityRepository repository})
      : _repository = repository;

  final CommunityRepository _repository;

  String? _nickname;
  bool _rulesAccepted = false;
  String _activeRoomSlug = 'acolhimento';
  List<CommunityRoomModel> _rooms = <CommunityRoomModel>[];
  final Set<String> _supportedMessageIds = <String>{};
  final Set<String> _hiddenMessageIds = <String>{};

  bool _isLoading = false;
  bool _isSending = false;
  String? _bannerMessage;
  CommunityRiskSignal? _activeRiskSignal;

  String? get nickname => _nickname;
  bool get hasJoined => _nickname != null && _rulesAccepted;
  bool get rulesAccepted => _rulesAccepted;
  String get activeRoomSlug => _activeRoomSlug;
  List<CommunityRoomModel> get rooms =>
      List<CommunityRoomModel>.unmodifiable(_rooms);
  bool get isLoading => _isLoading;
  bool get isSending => _isSending;
  String? get bannerMessage => _bannerMessage;
  CommunityRiskSignal? get activeRiskSignal => _activeRiskSignal;
  bool get isUsingLocalFallback => _repository.isUsingLocalFallback;

  CommunityRoomModel? get activeRoom {
    for (final CommunityRoomModel room in _rooms) {
      if (room.slug == _activeRoomSlug) return room;
    }
    return _rooms.isNotEmpty ? _rooms.first : null;
  }

  bool isSupported(String messageId) => _supportedMessageIds.contains(messageId);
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
    final String? nickError = CommunitySafetyGuard.validateNickname(rawNickname);
    if (nickError != null) return nickError;
    if (!acceptedRules) {
      return 'Para entrar, confirme que leu os combinados.';
    }

    _nickname = rawNickname.trim();
    _rulesAccepted = true;
    notifyListeners();
    await loadRooms();
    return null;
  }

  Future<void> loadRooms() async {
    _isLoading = true;
    notifyListeners();
    try {
      _rooms = await _repository.fetchRooms();
      if (_rooms.isNotEmpty &&
          !_rooms.any((CommunityRoomModel r) => r.slug == _activeRoomSlug)) {
        _activeRoomSlug = _rooms.first.slug;
      }
    } finally {
      _isLoading = false;
      notifyListeners();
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

  /// Envia mensagem com proteção anti-PII e detecção de risco 190/188 (US-10.2).
  Future<bool> sendMessage(String rawText) async {
    if (!hasJoined || _isSending) return false;

    final String? validationError = CommunitySafetyGuard.validateMessage(rawText);
    if (validationError != null) {
      _bannerMessage = validationError;
      _activeRiskSignal = null;
      notifyListeners();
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

      _rooms = _rooms.map<CommunityRoomModel>((CommunityRoomModel r) {
        if (r.slug != _activeRoomSlug) return r;
        final List<CommunityMessageModel> updated =
            List<CommunityMessageModel>.of(r.messages)..add(result.message);
        if (result.autoReply != null) {
          updated.add(result.autoReply!);
        }
        return r.copyWith(messages: updated);
      }).toList();

      if (result.riskSignal == CommunityRiskSignal.perigoAgora) {
        _activeRiskSignal = CommunityRiskSignal.perigoAgora;
        _bannerMessage =
            'Se você está em perigo agora, ligue 190. Se puder, use a Saída Rápida no topo da tela.';
      } else if (result.riskSignal == CommunityRiskSignal.riscoVida) {
        _activeRiskSignal = CommunityRiskSignal.riscoVida;
        _bannerMessage =
            'Você não precisa passar por isso sozinha. Ligue 188 (CVV), 24h e gratuito. Em perigo, ligue 190.';
      }
      return true;
    } finally {
      _isSending = false;
      notifyListeners();
    }
  }

  Future<void> toggleSupport(CommunityMessageModel message) async {
    if (_supportedMessageIds.contains(message.id)) return;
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
    notifyListeners();
    await _repository.supportMessage(message.id);
  }

  Future<void> reportMessage(
    CommunityMessageModel message,
    String reason,
  ) async {
    _hiddenMessageIds.add(message.id);
    notifyListeners();
    await _repository.reportMessage(message: message, reason: reason);
  }
}
