import 'package:flutter/foundation.dart';

import '../../../../data/repositories/support_network_repository.dart';
import '../../../../data/services/api_exception.dart';
import '../../../../domain/constants/support_catalog.dart';
import '../../../../domain/models/support_result_item.dart';
import '../../../../domain/models/triage_models.dart';
import '../../../../domain/use_cases/triage_engine.dart';

/// ViewModel MVVM para o fluxo de triagem guiada (9 perguntas Sim/Não + busca).
class TriageViewModel extends ChangeNotifier {
  TriageViewModel({
    required SupportNetworkRepository networkRepository,
  }) : _networkRepository = networkRepository;

  final SupportNetworkRepository _networkRepository;

  final List<String> _history = <String>[];
  String _currentQuestionId = TriageEngine.initialQuestionId;
  TriageOutcome? _outcome;

  List<SupportResultItem> _allServices = <SupportResultItem>[];
  bool _isLoadingNetwork = false;
  String? _networkError;
  bool _isFromCache = false;
  DateTime? _cachedAt;

  String? _selectedMunicipio;
  String _bairro = '';
  String? _municipioValidationError;
  TriageSearchOutput? _searchOutput;

  TriageQuestion get currentQuestion =>
      TriageEngine.questions[_currentQuestionId]!;
  TriageOutcome? get outcome => _outcome;
  bool get hasOutcome => _outcome != null;
  bool get canGoBack => _history.isNotEmpty;
  int get stepNumber => _history.length + 1;
  double get progress =>
      (stepNumber / TriageEngine.maxSteps).clamp(0.0, 1.0);

  bool get isLoadingNetwork => _isLoadingNetwork;
  String? get networkError => _networkError;
  bool get isFromCache => _isFromCache;
  DateTime? get cachedAt => _cachedAt;

  String? get selectedMunicipio => _selectedMunicipio;
  String get bairro => _bairro;
  String? get municipioValidationError => _municipioValidationError;
  TriageSearchOutput? get searchOutput => _searchOutput;

  /// Municípios ordenados combinando dados reais da API e catálogo de PE.
  List<String> get availableMunicipios {
    final Set<String> set = <String>{
      ...SupportCatalog.bairrosPorMunicipio.keys,
      ..._allServices
          .map((SupportResultItem s) => s.municipio.trim())
          .where((String m) => m.isNotEmpty),
    };
    final List<String> list = set.toList()..sort();
    return list;
  }

  List<String> get suggestedBairros {
    if (_selectedMunicipio == null) return const <String>[];
    return SupportCatalog.bairrosPorMunicipio[_selectedMunicipio!] ??
        const <String>[];
  }

  Future<void> loadNetwork({bool forceRefresh = false}) async {
    _isLoadingNetwork = true;
    _networkError = null;
    notifyListeners();

    try {
      final SupportNetworkSnapshot snapshot =
          await _networkRepository.fetchNetwork(forceRefresh: forceRefresh);
      _allServices = <SupportResultItem>[
        ...snapshot.unidades.map(SupportResultItem.fromUnit),
        ...snapshot.profissionais.map(SupportResultItem.fromVolunteer),
      ];
      _isFromCache = snapshot.isFromCache;
      _cachedAt = snapshot.cachedAt;
    } on ApiException catch (e) {
      _networkError = e.displayMessage;
    } catch (_) {
      _networkError = 'Não foi possível carregar os serviços de apoio.';
    } finally {
      _isLoadingNetwork = false;
      notifyListeners();
    }
  }

  void answer({required bool yes}) {
    final TriageQuestion question = currentQuestion;
    final String nextId = yes ? question.proximoSeSim : question.proximoSeNao;
    _history.add(_currentQuestionId);

    if (TriageEngine.questions.containsKey(nextId)) {
      _currentQuestionId = nextId;
      _outcome = null;
    } else {
      _outcome = TriageEngine.outcomes[nextId];
      _searchOutput = null;
    }
    notifyListeners();
  }

  void goBack() {
    if (_history.isEmpty) return;
    _currentQuestionId = _history.removeLast();
    _outcome = null;
    _searchOutput = null;
    _municipioValidationError = null;
    notifyListeners();
  }

  void restart() {
    _history.clear();
    _currentQuestionId = TriageEngine.initialQuestionId;
    _outcome = null;
    _searchOutput = null;
    _municipioValidationError = null;
    notifyListeners();
  }

  void selectMunicipio(String? value) {
    _selectedMunicipio = value;
    _municipioValidationError = null;
    notifyListeners();
  }

  void setBairro(String value) {
    _bairro = value;
    notifyListeners();
  }

  Future<void> searchServices() async {
    if (_outcome == null) return;
    if (_selectedMunicipio == null || _selectedMunicipio!.trim().isEmpty) {
      _municipioValidationError = 'Escolha um município para ver os serviços.';
      notifyListeners();
      return;
    }

    if (_allServices.isEmpty && !_isLoadingNetwork) {
      await loadNetwork();
    }

    _municipioValidationError = null;
    _searchOutput = TriageEngine.filterResults(
      allItems: _allServices,
      outcome: _outcome!,
      municipio: _selectedMunicipio!,
      bairro: _bairro,
    );
    notifyListeners();
  }
}
