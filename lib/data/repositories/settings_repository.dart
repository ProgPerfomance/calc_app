import 'package:calc_app/core/constants/app_constants.dart';
import 'package:hive/hive.dart';

class SettingsRepository {
  SettingsRepository(this._box);

  final Box<dynamic> _box;

  String getLocaleCode() {
    final locale = _box.get('locale_code');
    if (locale is String && locale.isNotEmpty) {
      return locale;
    }
    return AppConstants.defaultLocale;
  }

  Future<void> setLocaleCode(String value) {
    return _box.put('locale_code', value);
  }
}
