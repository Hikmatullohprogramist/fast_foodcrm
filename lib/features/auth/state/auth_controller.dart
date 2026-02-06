import 'package:flutter/foundation.dart';

import '../data/auth_repository.dart';
import '../model/app_user.dart';

class AuthController extends ChangeNotifier {
  AuthController(this._repository);

  final AuthRepository _repository;
  AppUser? _currentUser;
  bool _isBusy = false;
  String? _errorMessage;

  AppUser? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;
  bool get isBusy => _isBusy;
  String? get errorMessage => _errorMessage;

  Future<bool> login(String pin) async {
    _setBusy(true);
    _errorMessage = null;
    final user = await _repository.loginWithPin(pin);
    if (user == null) {
      _errorMessage = 'PIN noto\'g\'ri.';
      _setBusy(false);
      return false;
    }
    _currentUser = user;
    _setBusy(false);
    return true;
  }

  Future<bool> verifyAdminPin(String pin) async {
    _setBusy(true);
    _errorMessage = null;
    final ok = await _repository.verifyAdminPin(pin);
    if (!ok) {
      _errorMessage = 'Admin PIN noto‘g‘ri.';
    }
    _setBusy(false);
    return ok;
  }

  void logout() {
    _currentUser = null;
    notifyListeners();
  }

  void _setBusy(bool value) {
    _isBusy = value;
    notifyListeners();
  }
}
