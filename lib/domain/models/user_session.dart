import 'user_role.dart';

/// Dados básicos da usuária autenticada retornados por `/api/v1/auth/*`.
class UserAccount {
  const UserAccount({
    required this.id,
    required this.nome,
    required this.email,
    required this.role,
    this.cidadeUf,
    this.criadoEm,
  });

  final String id;
  final String nome;
  final String email;
  final String? cidadeUf;
  final UserRole role;
  final DateTime? criadoEm;

  String get firstName {
    final String cleaned = nome.trim();
    if (cleaned.isEmpty) return email.split('@').first;
    return cleaned.split(RegExp(r'\s+')).first;
  }

  String get initials {
    final List<String> parts = nome
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) {
      return email.isNotEmpty ? email[0].toUpperCase() : '?';
    }
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  factory UserAccount.fromJson(Map<String, dynamic> json) {
    return UserAccount(
      id: json['id'] as String,
      nome: (json['nome'] as String?) ?? '',
      email: json['email'] as String,
      cidadeUf: json['cidadeUf'] as String?,
      role: UserRole.fromApi(json['role'] as String?),
      criadoEm: json['criadoEm'] != null
          ? DateTime.tryParse(json['criadoEm'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'nome': nome,
      'email': email,
      'cidadeUf': cidadeUf,
      'role': role.apiValue,
      'criadoEm': criadoEm?.toIso8601String(),
    };
  }
}

/// Sessão JWT ativa armazenada no dispositivo via `flutter_secure_storage`.
class UserSession {
  const UserSession({
    required this.token,
    required this.expiresAt,
    required this.user,
  });

  final String token;
  final DateTime expiresAt;
  final UserAccount user;

  bool isExpired({DateTime? now}) {
    final DateTime reference = now ?? DateTime.now();
    return !expiresAt.isAfter(reference);
  }

  /// Retorna `true` quando a sessão ainda é válida mas expira dentro de [window].
  bool isNearExpiry({
    DateTime? now,
    Duration window = const Duration(minutes: 10),
  }) {
    final DateTime reference = now ?? DateTime.now();
    return !isExpired(now: reference) &&
        expiresAt.difference(reference) <= window;
  }

  factory UserSession.fromJson(Map<String, dynamic> json) {
    return UserSession(
      token: json['token'] as String,
      expiresAt: DateTime.parse(json['expiresAt'] as String),
      user: UserAccount.fromJson(json['user'] as Map<String, dynamic>),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'token': token,
      'expiresAt': expiresAt.toIso8601String(),
      'user': user.toJson(),
    };
  }
}
