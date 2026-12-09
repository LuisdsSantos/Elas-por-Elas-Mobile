import 'package:flutter/foundation.dart';

import '../../../../data/models/tipo_servico_model.dart';
import '../../../../data/models/unidade_apoio_model.dart';
import '../../../../data/repositories/admin_units_repository.dart';
import '../../../../data/services/api_exception.dart';
import '../../../../domain/constants/support_catalog.dart';

/// ViewModel MVVM do Painel Administrativo de Pontos de Apoio (EP-09).
class AdminPanelViewModel extends ChangeNotifier {
  AdminPanelViewModel({required AdminUnitsRepository repository})
      : _repository = repository;

  final AdminUnitsRepository _repository;

  List<UnidadeApoioModel> _units = <UnidadeApoioModel>[];
  List<TipoServicoModel> _serviceTypes = <TipoServicoModel>[];

  bool _isLoading = false;
  bool _isMutating = false;
  String? _errorMessage;
  String? _feedbackMessage;

  String _searchQuery = '';
  String? _selectedCategory;

  List<UnidadeApoioModel> get allUnits =>
      List<UnidadeApoioModel>.unmodifiable(_units);
  List<TipoServicoModel> get serviceTypes =>
      List<TipoServicoModel>.unmodifiable(_serviceTypes);

  bool get isLoading => _isLoading;
  bool get isMutating => _isMutating;
  String? get errorMessage => _errorMessage;
  String? get feedbackMessage => _feedbackMessage;
  String get searchQuery => _searchQuery;
  String? get selectedCategory => _selectedCategory;

  // KPIs do dashboard (US-09.1)
  int get totalUnits => _units.length;
  int get unitsOnMapCount =>
      _units.where((UnidadeApoioModel u) => u.hasCoordinates).length;
  int get citiesCount => _units
      .map((UnidadeApoioModel u) => u.cidade.trim())
      .where((String c) => c.isNotEmpty)
      .toSet()
      .length;

  /// Lista filtrada por busca normalizada e categoria (US-09.2).
  List<UnidadeApoioModel> get filteredUnits {
    final String term = SupportCatalog.normalize(_searchQuery);
    return _units.where((UnidadeApoioModel u) {
      if (_selectedCategory != null &&
          u.resolvedCategory != _selectedCategory) {
        return false;
      }
      if (term.isNotEmpty) {
        final String haystack = SupportCatalog.normalize(
          '${u.nome} ${u.bairro ?? ''} ${u.cidade} ${u.endereco ?? ''}',
        );
        if (!haystack.contains(term)) return false;
      }
      return true;
    }).toList();
  }

  Future<void> loadAll() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final List<dynamic> results =
          await Future.wait<dynamic>(<Future<dynamic>>[
        _repository.fetchServiceTypes(),
        _repository.fetchUnits(),
      ]);
      _serviceTypes = results[0] as List<TipoServicoModel>;
      _units = results[1] as List<UnidadeApoioModel>;
    } on ApiException catch (e) {
      _errorMessage = e.displayMessage;
    } catch (_) {
      _errorMessage = 'Não foi possível carregar os pontos de apoio.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setSearchQuery(String value) {
    _searchQuery = value;
    notifyListeners();
  }

  void selectCategory(String? category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void clearFeedback() {
    if (_feedbackMessage != null) {
      _feedbackMessage = null;
      notifyListeners();
    }
  }

  Future<UnidadeApoioModel?> createUnit(AdminUnitPayload payload) async {
    _isMutating = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final UnidadeApoioModel created = await _repository.createUnit(payload);
      _units = await _repository.fetchUnits();
      _feedbackMessage = 'Ponto de apoio "${created.nome}" cadastrado!';
      return created;
    } on ApiException catch (e) {
      _errorMessage = e.displayMessage;
      return null;
    } catch (_) {
      _errorMessage = 'Não foi possível cadastrar o ponto de apoio.';
      return null;
    } finally {
      _isMutating = false;
      notifyListeners();
    }
  }

  Future<UnidadeApoioModel?> updateUnit(
    String id,
    AdminUnitPayload payload,
  ) async {
    _isMutating = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final UnidadeApoioModel updated =
          await _repository.updateUnit(id, payload);
      _units = await _repository.fetchUnits();
      _feedbackMessage = 'Ponto de apoio "${updated.nome}" atualizado!';
      return updated;
    } on ApiException catch (e) {
      _errorMessage = e.displayMessage;
      return null;
    } catch (_) {
      _errorMessage = 'Não foi possível atualizar o ponto de apoio.';
      return null;
    } finally {
      _isMutating = false;
      notifyListeners();
    }
  }

  Future<bool> deleteUnit(String id) async {
    _isMutating = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.deleteUnit(id);
      _units = await _repository.fetchUnits();
      _feedbackMessage = 'Ponto de apoio excluído com sucesso.';
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.displayMessage;
      return false;
    } catch (_) {
      _errorMessage = 'Não foi possível excluir o ponto de apoio.';
      return false;
    } finally {
      _isMutating = false;
      notifyListeners();
    }
  }
}
