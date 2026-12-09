import '../../domain/models/user_session.dart';
import '../models/auth_models.dart';
import '../services/api_client.dart';
import 'session_repository.dart';

/// Repositório de autenticação e conta conectado a `/api/v1/auth/*`.
class AuthRepository {
  AuthRepository({
    required ApiClient apiClient,
    required SessionRepository sessionRepository,
  })  : _apiClient = apiClient,
        _sessionRepository = sessionRepository;

  final ApiClient _apiClient;
  final SessionRepository _sessionRepository;

  Future<UserSession> login({
    required String email,
    required String senha,
  }) async {
    final dynamic data = await _apiClient.post(
      '/auth/login',
      body: <String, dynamic>{
        'email': email.trim().toLowerCase(),
        'senha': senha,
      },
    );
    final AuthResponseDto dto =
        AuthResponseDto.fromJson(data as Map<String, dynamic>);
    final UserSession session = dto.toSession();
    await _sessionRepository.saveSession(session);
    return session;
  }

  Future<UserSession> registerUser({
    required String nome,
    required String email,
    required String senha,
    String? municipio,
  }) async {
    final String? cidadeUf =
        (municipio != null && municipio.trim().isNotEmpty)
            ? '${municipio.trim()}, PE'
            : null;
    final dynamic data = await _apiClient.post(
      '/auth/cadastro',
      body: <String, dynamic>{
        'nome': nome.trim(),
        'email': email.trim().toLowerCase(),
        'senha': senha,
        'cidadeUf': cidadeUf,
      },
    );
    final AuthResponseDto dto =
        AuthResponseDto.fromJson(data as Map<String, dynamic>);
    final UserSession session = dto.toSession();
    await _sessionRepository.saveSession(session);
    return session;
  }

  Future<CadastroVoluntariaResponseDto> registerVolunteer({
    required String nome,
    required String email,
    required String senha,
    required String telefone,
    required String area,
    required String registroProfissional,
    String? municipio,
  }) async {
    final String? cidadeUf =
        (municipio != null && municipio.trim().isNotEmpty)
            ? '${municipio.trim()}, PE'
            : null;
    final dynamic data = await _apiClient.post(
      '/auth/cadastro-voluntaria',
      body: <String, dynamic>{
        'nome': nome.trim(),
        'email': email.trim().toLowerCase(),
        'senha': senha,
        'telefone': telefone.trim(),
        'area': area,
        'registroProfissional': registroProfissional.trim(),
        'cidadeUf': cidadeUf,
      },
    );
    final CadastroVoluntariaResponseDto dto =
        CadastroVoluntariaResponseDto.fromJson(data as Map<String, dynamic>);
    await _sessionRepository.saveSession(dto.auth.toSession());
    return dto;
  }

  Future<UserAccount> fetchMe() async {
    final dynamic data = await _apiClient.get('/auth/me', authenticated: true);
    final UserAccount account =
        UserAccount.fromJson(data as Map<String, dynamic>);
    final UserSession? current = _sessionRepository.session;
    if (current != null) {
      await _sessionRepository.saveSession(
        UserSession(
          token: current.token,
          expiresAt: current.expiresAt,
          user: account,
        ),
      );
    }
    return account;
  }

  Future<UserAccount> updateCidadeUf(String? municipio) async {
    final String? cidadeUf =
        (municipio != null && municipio.trim().isNotEmpty)
            ? '${municipio.trim()}, PE'
            : null;
    final dynamic data = await _apiClient.patch(
      '/auth/me',
      body: <String, dynamic>{'cidadeUf': cidadeUf},
      authenticated: true,
    );
    final UserAccount updated =
        UserAccount.fromJson(data as Map<String, dynamic>);
    final UserSession? current = _sessionRepository.session;
    if (current != null) {
      await _sessionRepository.saveSession(
        UserSession(
          token: current.token,
          expiresAt: current.expiresAt,
          user: updated,
        ),
      );
    }
    return updated;
  }

  Future<void> logout() => _sessionRepository.clearSession();
}
