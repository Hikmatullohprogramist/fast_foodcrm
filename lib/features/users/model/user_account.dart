import '../../auth/model/app_user.dart';

class UserAccount {
  UserAccount({
    required this.id,
    required this.name,
    required this.role,
    required this.isActive,
  });

  final int id;
  final String name;
  final UserRole role;
  final bool isActive;
}
