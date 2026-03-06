import 'package:calc_app/data/repositories/settings_repository.dart';
import 'package:flutter/material.dart';

class AppViewModel extends ChangeNotifier {
  AppViewModel(this._settingsRepository)
    : _localeCode = _settingsRepository.getLocaleCode();

  final SettingsRepository _settingsRepository;

  String _localeCode;

  Locale get locale => Locale(_localeCode);

  Future<void> setLocale(String localeCode) async {
    if (_localeCode == localeCode) {
      return;
    }

    _localeCode = localeCode;
    await _settingsRepository.setLocaleCode(localeCode);
    notifyListeners();
  }
}
