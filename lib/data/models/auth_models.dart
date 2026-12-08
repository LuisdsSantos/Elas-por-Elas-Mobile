import '../../domain/models/user_session.dart';
import 'profissional_model.dart';

/// Resposta de autenticação (`POST /api/v1/auth/login` e `/auth/cadastro`).
class AuthResponseDto {
  const AuthResponseDto({
    required this.token,
    required this.tipo,
    required this.expiraEmMinutos,
    required this.usuaria,
  });

  final String token;
  final String tipo;
  final int expiraEmMinutos;
  final UserAccount usuaria;

  factory AuthResponseDto.fromJson(Map<String, dynamic> json) {
    return AuthResponseDto(
      token: json['token'] as String,
      tipo: (json['tipo'] as String?) ?? 'Bearer',
      expiraEmMinutos: (json['expiraEmMinutos'] as num).toInt(),
      usuaria: UserAccount.fromJson(json['usuaria'] as Map<String, dynamic>),
    );
  }

  UserSession toSession({DateTime? now}) {
    final DateTime baseTime = now ?? DateTime.now();
    return UserSession(
      token: token,
      expiresAt: baseTime.add(Duration(minutes: expiraEmMinutos)),
      user: usuaria,
    );
  }
}

/// Resposta do cadastro unificado de voluntária (`POST /api/v1/auth/cadastro-voluntaria`).
class CadastroVoluntariaResponseDto {
  const CadastroVoluntariaResponseDto({
    required this.auth,
    required this.perfil,
  });

  final AuthResponseDto auth;
  final ProfissionalModel perfil;

  factory CadastroVoluntariaResponseDto.fromJson(Map<String, dynamic> json) {
    return CadastroVoluntariaResponseDto(
      auth: AuthResponseDto.fromJson(json['auth'] as Map<String, dynamic>),
      perfil:
          ProfissionalModel.fromJson(json['perfil'] as Map<String, dynamic>),
    );
  }
}
