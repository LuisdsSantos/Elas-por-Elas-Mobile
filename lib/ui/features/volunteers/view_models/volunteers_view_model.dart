import 'package:flutter/foundation.dart';

import '../../../../data/models/profissional_model.dart';
import '../../../../data/repositories/support_network_repository.dart';
import '../../../../data/services/api_exception.dart';
import '../../../../domain/constants/support_catalog.dart';

/// ViewModel MVVM para o diretório de profissionais voluntárias (EP-06).
class VolunteersViewModel extends ChangeNotifier {
  VolunteersViewModel({
    required SupportNetworkRepository networkRepository,
  }) : _networkRepository = networkRepository;

  final SupportNetworkRepository _networkRepository;

  List<ProfissionalModel> _allVolunteers = <ProfissionalModel>[];
  bool _isLoading = false;
  String? _errorMessage;
  bool _isFromCache = false;
  DateTime? _cachedAt;

  String _searchQuery = '';
  String? _selectedArea;
  String? _selectedMunicipio;
  String? _selectedModalidade;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isFromCache => _isFromCache;
  DateTime? get cachedAt => _cachedAt;

  String get searchQuery => _searchQuery;
  String? get selectedArea => _selectedArea;
  String? get selectedMunicipio => _selectedMunicipio;
  String? get selectedModalidade => _selectedModalidade;

  int get totalCount => _allVolunteers.length;

  int get activeAreasCount => _allVolunteers
      .map((ProfissionalModel p) => p.area)
      .whereType<String>()
      .where((String a) => a.isNotEmpty)
      .toSet()
      .length;

  bool get hasActiveFilters =>
      _searchQuery.trim().isNotEmpty ||
      _selectedArea != null ||
      _selectedMunicipio != null ||
      _selectedModalidade != null;

  List<String> get availableMunicipios {
    final List<String> list = _allVolunteers
        .map((ProfissionalModel p) => p.municipio)
        .where((String m) => m.isNotEmpty)
        .toSet()
        .toList()
      ..sort();
    return list;
  }

  List<ProfissionalModel> get filteredVolunteers {
    final String term = SupportCatalog.normalize(_searchQuery);
    return _allVolunteers.where((ProfissionalModel v) {
      if (_selectedArea != null && v.area != _selectedArea) {
        return false;
      }
      if (_selectedMunicipio != null && v.municipio != _selectedMunicipio) {
        return false;
      }
      if (_selectedModalidade != null &&
          !v.modalidades.contains(_selectedModalidade)) {
        return false;
      }
      if (term.isNotEmpty) {
        final String servicesText = v.servicos
            .map((s) => SupportCatalog.serviceLabel(s.codigo))
            .join(' ');
        final String haystack = SupportCatalog.normalize(
          '${v.nome} ${v.profissao ?? ''} ${v.biografia ?? ''} $servicesText ${v.municipio}',
        );
        if (!haystack.contains(term)) {
          return false;
        }
      }
      return true;
    }).toList();
  }

  Future<void> load({bool forceRefresh = false}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final SupportNetworkSnapshot snapshot =
          await _networkRepository.fetchNetwork(forceRefresh: forceRefresh);
      _allVolunteers = snapshot.profissionais;
      _isFromCache = snapshot.isFromCache;
      _cachedAt = snapshot.cachedAt;
    } on ApiException catch (e) {
      _errorMessage = e.displayMessage;
    } catch (_) {
      _errorMessage = 'Não foi possível carregar a rede de voluntárias.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setSearchQuery(String value) {
    _searchQuery = value;
    notifyListeners();
  }

  void selectArea(String? area) {
    _selectedArea = _selectedArea == area ? null : area;
    notifyListeners();
  }

  void selectMunicipio(String? municipio) {
    _selectedMunicipio = municipio;
    notifyListeners();
  }

  void selectModalidade(String? modalidade) {
    _selectedModalidade = modalidade;
    notifyListeners();
  }

  void clearFilters() {
    _searchQuery = '';
    _selectedArea = null;
    _selectedMunicipio = null;
    _selectedModalidade = null;
    notifyListeners();
  }
}
