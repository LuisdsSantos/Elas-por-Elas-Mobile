/// Papéis de acesso suportados pelo back-end (`elas-por-elas`).
enum UserRole {
  user('USER'),
  voluntaria('VOLUNTARIA'),
  admin('ADMIN');

  const UserRole(this.apiValue);

  final String apiValue;

  static UserRole fromApi(String? value) {
    return switch (value?.toUpperCase()) {
      'ADMIN' => UserRole.admin,
      'VOLUNTARIA' => UserRole.voluntaria,
      _ => UserRole.user,
    };
  }
}
