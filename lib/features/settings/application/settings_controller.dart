import 'package:flutter/foundation.dart';

import '../domain/entities/app_settings.dart';
import '../domain/repositories/settings_repository.dart';

class SettingsController extends ChangeNotifier {
  SettingsController(this._repository);

  final SettingsRepository _repository;

  AppSettings _settings = const AppSettings();
  bool _disposed = false;

  AppSettings get settings => _settings;
  bool get hapticsEnabled => _settings.hapticsEnabled;
  bool get ambientMotion => _settings.ambientMotion;

  Future<void> load() async {
    try {
      _settings = await _repository.load();
    } catch (_) {
      _settings = const AppSettings();
    }
    _safeNotify();
  }

  Future<void> setHapticsEnabled(bool value) =>
      _update(_settings.copyWith(hapticsEnabled: value));

  Future<void> setAmbientMotion(bool value) =>
      _update(_settings.copyWith(ambientMotion: value));

  Future<void> _update(AppSettings next) async {
    if (next == _settings) return;
    _settings = next;
    _safeNotify();
    try {
      await _repository.save(next);
    } catch (_) {
      // La preferencia sigue activa en memoria aunque falle el guardado.
    }
  }

  void _safeNotify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
