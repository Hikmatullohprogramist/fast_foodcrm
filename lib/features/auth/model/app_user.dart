class AppUser {
  AppUser({
    required this.id,
    required this.name,
    required this.role,
  });

  final int id;
  final String name;
  final UserRole role;

  bool get isAdmin => role == UserRole.admin;
}

enum UserRole { admin, cashier }

UserRole userRoleFromDb(String value) {
  switch (value) {
    case 'admin':
      return UserRole.admin;
    case 'cashier':
      return UserRole.cashier;
    default:
      return UserRole.cashier;
  }
}

String userRoleToDb(UserRole role) {
  switch (role) {
    case UserRole.admin:
      return 'admin';
    case UserRole.cashier:
      return 'cashier';
  }
}
