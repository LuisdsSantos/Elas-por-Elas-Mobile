import 'package:flutter/foundation.dart';

import '../../../../data/models/community_models.dart';
import '../../../../data/models/profissional_model.dart';
import '../../../../data/repositories/auth_repository.dart';
import '../../../../data/repositories/community_repository.dart';
import '../../../../data/repositories/volunteer_profile_repository.dart';
import '../../../../data/services/api_exception.dart';

/// Item individual do checklist de completude do perfil da voluntária (US-08.2).
class ProfileChecklistItem {
  const ProfileChecklistItem({
    required this.label,
    required this.completed,
  });

  final String label;
  final bool completed;
}

/// ViewModel MVVM para o Painel da Profissional Voluntária (EP-08).
class VolunteerPanelViewModel extends ChangeNotifier {
  VolunteerPanelViewModel({
    required VolunteerProfileRepository profileRepository,
    required AuthRepository authRepository,
    CommunityRepository? communityRepository,
  })  : _profileRepository = profileRepository,
        _authRepository = authRepository,
        _communityRepository = communityRepository;

  final VolunteerProfileRepository _profileRepository;
  final AuthRepository _authRepository;
  final CommunityRepository? _communityRepository;

  ProfissionalModel? _profile;
  ModerationDashboardModel? _moderation;
  bool _isLoading = false;
  bool _isSaving = false;
  bool _isTogglingAvailability = false;
  bool _isModerating = false;
  String? _errorMessage;
  String? _availabilityError;
  String? _saveSuccessMessage;
  String? _moderationFeedback;
  String? _moderationError;

  ProfissionalModel? get profile => _profile;
  ModerationDashboardModel? get moderation => _moderation;
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  bool get isTogglingAvailability => _isTogglingAvailability;
  bool get isModerating => _isModerating;
  String? get errorMessage => _errorMessage;
  String? get availabilityError => _availabilityError;
  String? get saveSuccessMessage => _saveSuccessMessage;
  String? get moderationFeedback => _moderationFeedback;
  String? get moderationError => _moderationError;

  /// Checklist de 5 critérios idêntico a `itensPerfil()` em `js/painel.js`.
  List<ProfileChecklistItem> get checklist {
    final ProfissionalModel? p = _profile;
    if (p == null) return const <ProfileChecklistItem>[];
    return <ProfileChecklistItem>[
      ProfileChecklistItem(
        label: 'Apresentação com pelo menos 60 caracteres',
        completed: (p.biografia ?? '').trim().length >= 60,
      ),
      ProfileChecklistItem(
        label: 'Como você pode ajudar',
        completed: p.servicos.isNotEmpty,
      ),
      ProfileChecklistItem(
        label: 'Formas de atendimento',
        completed: p.modalidades.isNotEmpty,
      ),
      ProfileChecklistItem(
        label: 'Dias e horários',
        completed: (p.disponibilidade ?? '').trim().isNotEmpty,
      ),
      ProfileChecklistItem(
        label: 'Telefone de contato',
        completed: (p.telefone ?? '').trim().isNotEmpty,
      ),
    ];
  }

  int get completionPercent {
    final List<ProfileChecklistItem> items = checklist;
    if (items.isEmpty) return 0;
    final int done = items.where((ProfileChecklistItem i) => i.completed).length;
    return ((done / items.length) * 100).round();
  }

  Future<void> loadProfile() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _profile = await _profileRepository.fetchMyProfile();
      await loadModeration();
    } on ApiException catch (e) {
      _errorMessage = e.isNotFound
          ? 'Esta conta não tem um perfil de voluntária. Faça o cadastro de voluntária para usar o painel.'
          : e.displayMessage;
    } catch (_) {
      _errorMessage = 'Não foi possível carregar seu perfil profissional.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> toggleAvailability(bool disponivel) async {
    if (_profile == null || _isTogglingAvailability) return false;
    _isTogglingAvailability = true;
    _availabilityError = null;
    notifyListeners();

    try {
      _profile = await _profileRepository.setAvailability(disponivel);
      return true;
    } on ApiException catch (e) {
      _availabilityError = e.displayMessage;
      return false;
    } catch (_) {
      _availabilityError = 'Não foi possível atualizar sua disponibilidade.';
      return false;
    } finally {
      _isTogglingAvailability = false;
      notifyListeners();
    }
  }

  Future<bool> saveProfile(VolunteerProfileUpdatePayload payload) async {
    _isSaving = true;
    _errorMessage = null;
    _saveSuccessMessage = null;
    notifyListeners();

    try {
      _profile = await _profileRepository.updateMyProfile(payload);
      _saveSuccessMessage = 'Alterações salvas com sucesso!';
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.displayMessage;
      return false;
    } catch (_) {
      _errorMessage = 'Não foi possível salvar as alterações agora.';
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<void> loadModeration() async {
    if (_communityRepository == null) return;
    _moderationError = null;
    try {
      _moderation = await _communityRepository.fetchModerationDashboard();
    } on ApiException catch (e) {
      _moderationError = e.displayMessage;
    } catch (_) {
      _moderationError =
          'Não foi possível carregar os dados de moderação agora.';
    }
    notifyListeners();
  }

  Future<void> decideReport(String reportId, String decision) async {
    if (_communityRepository == null || _isModerating) return;
    _isModerating = true;
    _moderationFeedback = null;
    _moderationError = null;
    notifyListeners();
    try {
      await _communityRepository.decideReport(
        reportId: reportId,
        decision: decision,
      );
      _moderation = await _communityRepository.fetchModerationDashboard();
      _moderationFeedback = 'Decisão registrada na fila de moderação.';
    } on ApiException catch (e) {
      _moderationError = 'Falha ao registrar decisão: ${e.displayMessage}';
    } catch (_) {
      _moderationError = 'Não foi possível registrar a decisão agora.';
    } finally {
      _isModerating = false;
      notifyListeners();
    }
  }

  Future<void> acknowledgeRiskAlert(String messageId) async {
    if (_communityRepository == null || _isModerating) return;
    _isModerating = true;
    _moderationError = null;
    notifyListeners();
    try {
      await _communityRepository.acknowledgeRiskAlert(messageId);
      _moderation = await _communityRepository.fetchModerationDashboard();
      _moderationFeedback = 'Alerta marcado como acompanhado.';
    } on ApiException catch (e) {
      _moderationError = 'Falha ao atualizar alerta: ${e.displayMessage}';
    } catch (_) {
      _moderationError = 'Não foi possível atualizar o alerta agora.';
    } finally {
      _isModerating = false;
      notifyListeners();
    }
  }

  Future<bool> replyAsModeration({
    required String roomSlug,
    required String text,
  }) async {
    if (_communityRepository == null || text.trim().isEmpty || _isModerating) {
      return false;
    }
    _isModerating = true;
    _moderationFeedback = null;
    _moderationError = null;
    notifyListeners();
    try {
      await _communityRepository.replyAsModeration(
        roomSlug: roomSlug,
        text: text,
      );
      _moderationFeedback = 'Mensagem publicada como Moderação na roda.';
      return true;
    } on ApiException catch (e) {
      _moderationError = 'Mensagem não enviada: ${e.displayMessage}';
      return false;
    } catch (_) {
      _moderationError = 'Não foi possível publicar na roda agora.';
      return false;
    } finally {
      _isModerating = false;
      notifyListeners();
    }
  }

  Future<void> toggleShift(String shiftId) async {
    if (_communityRepository == null || _isModerating) return;
    _isModerating = true;
    _moderationFeedback = null;
    _moderationError = null;
    notifyListeners();
    try {
      await _communityRepository.toggleShift(shiftId);
      _moderation = await _communityRepository.fetchModerationDashboard();
    } on ApiException catch (e) {
      _moderationError = 'Não foi possível atualizar o turno: ${e.displayMessage}';
    } catch (_) {
      _moderationError = 'Não foi possível atualizar o turno agora.';
    } finally {
      _isModerating = false;
      notifyListeners();
    }
  }

  Future<bool> deactivateAccount() async {
    try {
      await _profileRepository.deactivateMyProfile();
      await _authRepository.logout();
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.displayMessage;
      notifyListeners();
      return false;
    } catch (_) {
      _errorMessage = 'Não foi possível desativar seu perfil agora.';
      notifyListeners();
      return false;
    }
  }
}
