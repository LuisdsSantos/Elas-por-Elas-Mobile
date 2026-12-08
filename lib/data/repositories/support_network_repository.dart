import '../models/profissional_model.dart';
import '../models/unidade_apoio_model.dart';
import '../services/api_client.dart';
import '../services/api_exception.dart';
import '../services/local_cache_service.dart';

/// Resultado do carregamento da rede pública de apoio (unidades + voluntárias).
class SupportNetworkSnapshot {
  const SupportNetworkSnapshot({
    required this.unidades,
    required this.profissionais,
    required this.isFromCache,
    this.cachedAt,
  });

  final List<UnidadeApoioModel> unidades;
  final List<ProfissionalModel> profissionais;
  final bool isFromCache;
  final DateTime? cachedAt;
}

/// Repositório da rede de apoio com atualização pela API e fallback offline.
class SupportNetworkRepository {
  SupportNetworkRepository({
    required ApiClient apiClient,
    required LocalCacheService cacheService,
  })  : _apiClient = apiClient,
        _cacheService = cacheService;

  final ApiClient _apiClient;
  final LocalCacheService _cacheService;

  SupportNetworkSnapshot? _inMemorySnapshot;

  SupportNetworkSnapshot? get lastSnapshot => _inMemorySnapshot;

  /// Carrega `/unidades` e `/profissionais` em paralelo.
  ///
  /// Em caso de falha de rede e havendo cache salvo anteriormente, devolve
  /// o snapshot offline marcado com `isFromCache = true`.
  Future<SupportNetworkSnapshot> fetchNetwork({bool forceRefresh = false}) async {
    if (!forceRefresh && _inMemorySnapshot != null && !_inMemorySnapshot!.isFromCache) {
      return _inMemorySnapshot!;
    }

    try {
      final List<dynamic> results = await Future.wait<dynamic>(<Future<dynamic>>[
        _apiClient.get('/unidades'),
        _apiClient.get('/profissionais'),
      ]);

      final List<UnidadeApoioModel> unidades = (results[0] as List<dynamic>)
          .cast<Map<String, dynamic>>()
          .map(UnidadeApoioModel.fromJson)
          .toList();

      final List<ProfissionalModel> profissionais = (results[1] as List<dynamic>)
          .cast<Map<String, dynamic>>()
          .map(ProfissionalModel.fromJson)
          .toList();

      final DateTime now = DateTime.now();
      await _cacheService.saveSupportNetwork(
        unidades: unidades,
        profissionais: profissionais,
        timestamp: now,
      );

      final SupportNetworkSnapshot snapshot = SupportNetworkSnapshot(
        unidades: unidades,
        profissionais: profissionais,
        isFromCache: false,
        cachedAt: now,
      );
      _inMemorySnapshot = snapshot;
      return snapshot;
    } on ApiException {
      final CachedSupportNetwork? cached = _cacheService.readSupportNetwork();
      if (cached != null) {
        final SupportNetworkSnapshot offlineSnapshot = SupportNetworkSnapshot(
          unidades: cached.unidades,
          profissionais: cached.profissionais,
          isFromCache: true,
          cachedAt: cached.cachedAt,
        );
        _inMemorySnapshot = offlineSnapshot;
        return offlineSnapshot;
      }
      rethrow;
    }
  }

  void clearInMemoryCache() {
    _inMemorySnapshot = null;
  }
}
