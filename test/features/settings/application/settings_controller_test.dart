import 'package:flutter_test/flutter_test.dart';
import 'package:corazon_de_luz/features/settings/application/settings_controller.dart';
import 'package:corazon_de_luz/features/settings/domain/entities/app_settings.dart';

import '../../../helpers/fakes.dart';

void main() {
  group('SettingsController', () {
    test('carga los valores por defecto', () async {
      final repository = InMemorySettingsRepository();
      final controller = SettingsController(repository);
      addTearDown(controller.dispose);
      expect(controller.hapticsEnabled, isTrue);
      expect(controller.ambientMotion, isTrue);

      await controller.load();
      expect(controller.settings, const AppSettings());
    });

    test('carga los ajustes guardados', () async {
      final repository = InMemorySettingsRepository(
        settings: const AppSettings(
          hapticsEnabled: false,
          ambientMotion: false,
        ),
      );
      final controller = SettingsController(repository);
      addTearDown(controller.dispose);

      await controller.load();
      expect(controller.hapticsEnabled, isFalse);
      expect(controller.ambientMotion, isFalse);
    });

    test('cambiar un ajuste notifica y lo persiste', () async {
      final repository = InMemorySettingsRepository();
      final controller = SettingsController(repository);
      addTearDown(controller.dispose);
      await controller.load();
      var notifications = 0;
      controller.addListener(() => notifications++);

      await controller.setHapticsEnabled(false);
      expect(controller.hapticsEnabled, isFalse);
      expect(controller.ambientMotion, isTrue);
      expect(notifications, 1);
      expect(repository.settings.hapticsEnabled, isFalse);
      expect(repository.saveCalls, 1);

      await controller.setAmbientMotion(false);
      expect(controller.ambientMotion, isFalse);
      expect(notifications, 2);
      expect(repository.settings.ambientMotion, isFalse);
      expect(repository.saveCalls, 2);
    });

    test('asignar el mismo valor no notifica ni guarda', () async {
      final repository = InMemorySettingsRepository();
      final controller = SettingsController(repository);
      addTearDown(controller.dispose);
      await controller.load();
      var notifications = 0;
      controller.addListener(() => notifications++);

      await controller.setHapticsEnabled(true);
      expect(notifications, 0);
      expect(repository.saveCalls, 0);
    });

    test('un fallo de carga usa los valores por defecto', () async {
      final repository = InMemorySettingsRepository()..failLoad = true;
      final controller = SettingsController(repository);
      addTearDown(controller.dispose);
      await controller.load();
      expect(controller.settings, const AppSettings());
    });

    test('un fallo de guardado mantiene el ajuste en memoria', () async {
      final repository = InMemorySettingsRepository()..failSave = true;
      final controller = SettingsController(repository);
      addTearDown(controller.dispose);
      await controller.load();
      await controller.setAmbientMotion(false);
      expect(controller.ambientMotion, isFalse);
    });
  });
}
