import 'package:flutter/foundation.dart';

import '../models/meu_apoio_model.dart';
import '../services/api_client.dart';
import 'session_repository.dart';

/// Repositório reativo de favoritos ("Meu Apoio") conectado a `/api/v1/meu-apoio`.
///
/// Mantém o estado sincronizado entre Triagem, Mapa, Voluntárias e a aba Meu Apoio.
class MySupportRepository extends ChangeNotifier {
  MySupportRepository({
    required ApiClient apiClient,
    required SessionRepository sessionRepository,
  })  : _apiClient = apiClient,
        _sessionRepository = sessionRepository {
    _sessionRepository.addListener(_onSessionChanged);
  }

  final ApiClient _apiClient;
  final SessionRepository _sessionRepository;

  final Map<String, MeuApoioItemModel> _byTargetId =
      <String, MeuApoioItemModel>{};
  final Set<String> _busyTargetIds = <String>{};
  bool _isLoading = false;
  String? _errorMessage;

  List<MeuApoioItemModel> get items =>
      List<MeuApoioItemModel>.unmodifiable(_byTargetId.values);

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  bool isSaved(String targetId) => _byTargetId.containsKey(targetId);

  bool isBusy(String targetId) => _busyTargetIds.contains(targetId);

  void _onSessionChanged() {
    if (!_sessionRepository.isAuthenticated && _byTargetId.isNotEmpty) {
      clear();
    }
  }

  Future<void> load() async {
    if (!_sessionRepository.isAuthenticated) {
      clear();
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final dynamic data =
          await _apiClient.get('/meu-apoio', authenticated: true);
      final List<MeuApoioItemModel> fetched = (data as List<dynamic>)
          .cast<Map<String, dynamic>>()
          .map<MeuApoioItemModel>(MeuApoioItemModel.fromJson)
          .toList();

      _byTargetId
        ..clear()
        ..addEntries(
          fetched.map(
            (MeuApoioItemModel item) =>
                MapEntry<String, MeuApoioItemModel>(item.targetId, item),
          ),
        );
    } catch (e) {
      _errorMessage = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Alterna o estado de favorito de uma unidade ou profissional.
  Future<bool> toggleSave({
    required String targetId,
    required bool isUnit,
  }) async {
    if (_busyTargetIds.contains(targetId)) {
      return isSaved(targetId);
    }

    _busyTargetIds.add(targetId);
    notifyListeners();

    try {
      final MeuApoioItemModel? existing = _byTargetId[targetId];
      if (existing != null) {
        await _apiClient.delete(
          '/meu-apoio/${existing.id}',
          authenticated: true,
        );
        _byTargetId.remove(targetId);
        return false;
      } else {
        final dynamic data = await _apiClient.post(
          '/meu-apoio',
          body: isUnit
              ? <String, dynamic>{'unidadeId': targetId, 'profissionalId': null}
              : <String, dynamic>{
                  'unidadeId': null,
                  'profissionalId': targetId,
                },
          authenticated: true,
        );
        final MeuApoioItemModel created =
            MeuApoioItemModel.fromJson(data as Map<String, dynamic>);
        _byTargetId[targetId] = created;
        return true;
      }
    } finally {
      _busyTargetIds.remove(targetId);
      notifyListeners();
    }
  }

  Future<void> removeByRecordId(String recordId) async {
    String? targetKey;
    for (final MapEntry<String, MeuApoioItemModel> entry
        in _byTargetId.entries) {
      if (entry.value.id == recordId) {
        targetKey = entry.key;
        break;
      }
    }
    if (targetKey != null) {
      _busyTargetIds.add(targetKey);
      notifyListeners();
    }

    try {
      await _apiClient.delete('/meu-apoio/$recordId', authenticated: true);
      if (targetKey != null) {
        _byTargetId.remove(targetKey);
      }
    } finally {
      if (targetKey != null) {
        _busyTargetIds.remove(targetKey);
      }
      notifyListeners();
    }
  }

  void clear() {
    _byTargetId.clear();
    _busyTargetIds.clear();
    _errorMessage = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _sessionRepository.removeListener(_onSessionChanged);
    super.dispose();
  }
}
