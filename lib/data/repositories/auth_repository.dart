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

  /// Renova o token JWT da sessão ativa (`POST /api/v1/auth/refresh` — US-11.2).
  Future<UserSession?> refreshSession() async {
    if (!_sessionRepository.isAuthenticated) return null;
    try {
      final dynamic data = await _apiClient.post(
        '/auth/refresh',
        authenticated: true,
      );
      final AuthResponseDto dto =
          AuthResponseDto.fromJson(data as Map<String, dynamic>);
      final UserSession refreshed = dto.toSession();
      await _sessionRepository.saveSession(refreshed);
      return refreshed;
    } catch (_) {
      return null;
    }
  }

  /// Altera a senha da conta autenticada (`POST /api/v1/auth/alterar-senha` — US-11.2).
  Future<String> changePassword({
    required String senhaAtual,
    required String novaSenha,
  }) async {
    final dynamic data = await _apiClient.post(
      '/auth/alterar-senha',
      body: <String, dynamic>{
        'senhaAtual': senhaAtual,
        'novaSenha': novaSenha,
      },
      authenticated: true,
    );
    if (data is Map<String, dynamic> && data['mensagem'] is String) {
      return data['mensagem'] as String;
    }
    return 'Senha atualizada com sucesso.';
  }

  /// Solicita recuperação de senha por e-mail (`POST /api/v1/auth/recuperar-senha` — US-11.2).
  Future<String> requestPasswordRecovery({required String email}) async {
    final dynamic data = await _apiClient.post(
      '/auth/recuperar-senha',
      body: <String, dynamic>{'email': email.trim().toLowerCase()},
    );
    if (data is Map<String, dynamic> && data['mensagem'] is String) {
      return data['mensagem'] as String;
    }
    return 'Se existir uma conta com este e-mail, enviaremos as instruções de recuperação.';
  }

  /// Redefine a senha usando token de uso único recebido por e-mail (`POST /api/v1/auth/redefinir-senha`).
  Future<String> resetPassword({
    required String token,
    required String novaSenha,
  }) async {
    final dynamic data = await _apiClient.post(
      '/auth/redefinir-senha',
      body: <String, dynamic>{
        'token': token.trim(),
        'novaSenha': novaSenha,
      },
    );
    if (data is Map<String, dynamic> && data['mensagem'] is String) {
      return data['mensagem'] as String;
    }
    return 'Senha redefinida com sucesso.';
  }

  Future<void> logout() => _sessionRepository.clearSession();
}
