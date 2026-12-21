import 'package:shared_preferences/shared_preferences.dart';

import '../domain/entities/app_settings.dart';
import '../domain/repositories/settings_repository.dart';

class SharedPreferencesSettingsRepository implements SettingsRepository {
  SharedPreferencesSettingsRepository(this._preferences);

  static const String hapticsKey = 'corazon.settings.haptics';
  static const String ambientMotionKey = 'corazon.settings.ambientMotion';

  final SharedPreferences _preferences;

  @override
  Future<AppSettings> load() async {
    return AppSettings(
      hapticsEnabled: _preferences.getBool(hapticsKey) ?? true,
      ambientMotion: _preferences.getBool(ambientMotionKey) ?? true,
    );
  }

  @override
  Future<void> save(AppSettings settings) async {
    await _preferences.setBool(hapticsKey, settings.hapticsEnabled);
    await _preferences.setBool(ambientMotionKey, settings.ambientMotion);
  }
}
