import 'package:flutter/foundation.dart';

import '../../auth/model/app_user.dart';
import '../data/users_repository.dart';
import '../model/user_account.dart';

class UsersController extends ChangeNotifier {
  UsersController(this._repository);

  final UsersRepository _repository;
  List<UserAccount> _users = [];
  bool _isBusy = false;
  String? _errorMessage;

  List<UserAccount> get users => _users;
  bool get isBusy => _isBusy;
  String? get errorMessage => _errorMessage;

  Future<void> load() async {
    _setBusy(true);
    _errorMessage = null;
    try {
      _users = await _repository.fetchUsers();
    } catch (_) {
      _errorMessage = 'Userlar yuklanmadi.';
    }
    _setBusy(false);
  }

  Future<void> addUser({
    required String name,
    required UserRole role,
    required String pin,
  }) async {
    await _repository.createUser(name: name, role: role, pin: pin);
    await load();
  }

  Future<void> updateUser({
    required int id,
    required String name,
    required UserRole role,
    required bool isActive,
    String? newPin,
  }) async {
    await _repository.updateUser(
      id: id,
      name: name,
      role: role,
      isActive: isActive,
      newPin: newPin,
    );
    await load();
  }

  Future<void> setActive({
    required int id,
    required bool isActive,
  }) async {
    await _repository.setActive(id: id, isActive: isActive);
    await load();
  }

  void _setBusy(bool value) {
    _isBusy = value;
    notifyListeners();
  }
}
