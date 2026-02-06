import 'package:flutter/foundation.dart';

import '../data/telegram_settings_repository.dart';
import '../model/telegram_settings.dart';

class TelegramSettingsController extends ChangeNotifier {
  TelegramSettingsController(this._repository);

  final TelegramSettingsRepository _repository;
  TelegramSettings? _settings;
  bool _isBusy = false;
  String? _errorMessage;

  TelegramSettings? get settings => _settings;
  bool get isBusy => _isBusy;
  String? get errorMessage => _errorMessage;

  Future<void> load() async {
    _setBusy(true);
    _errorMessage = null;
    try {
      _settings = await _repository.fetch();
    } catch (_) {
      _errorMessage = 'Telegram sozlamalari yuklanmadi.';
    }
    _setBusy(false);
  }

  Future<void> save(TelegramSettings settings) async {
    _setBusy(true);
    _errorMessage = null;
    try {
      await _repository.save(settings);
      _settings = settings;
    } catch (_) {
      _errorMessage = 'Telegram sozlamalari saqlanmadi.';
    }
    _setBusy(false);
  }

  void _setBusy(bool value) {
    _isBusy = value;
    notifyListeners();
  }
}
