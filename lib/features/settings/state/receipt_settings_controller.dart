import 'package:flutter/foundation.dart';

import '../data/receipt_settings_repository.dart';
import '../model/receipt_settings.dart';

class ReceiptSettingsController extends ChangeNotifier {
  ReceiptSettingsController(this._repository);

  final ReceiptSettingsRepository _repository;
  ReceiptSettings? _settings;
  bool _isBusy = false;
  String? _errorMessage;

  ReceiptSettings? get settings => _settings;
  bool get isBusy => _isBusy;
  String? get errorMessage => _errorMessage;

  Future<void> load() async {
    _setBusy(true);
    _errorMessage = null;
    try {
      _settings = await _repository.fetch();
    } catch (_) {
      _errorMessage = 'Chek sozlamalari yuklanmadi.';
    }
    _setBusy(false);
  }

  Future<void> save(ReceiptSettings settings) async {
    _setBusy(true);
    _errorMessage = null;
    try {
      await _repository.save(settings);
      _settings = settings;
    } catch (_) {
      _errorMessage = 'Chek sozlamalari saqlanmadi.';
    }
    _setBusy(false);
  }

  void _setBusy(bool value) {
    _isBusy = value;
    notifyListeners();
  }
}
