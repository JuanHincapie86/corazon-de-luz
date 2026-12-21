import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:corazon_de_luz/app/app.dart';
import 'package:corazon_de_luz/core/theme/app_colors.dart';
import 'package:corazon_de_luz/features/game/application/campaign_controller.dart';
import 'package:corazon_de_luz/features/game/data/level_catalog.dart';
import 'package:corazon_de_luz/features/game/data/shared_preferences_game_repository.dart';
import 'package:corazon_de_luz/features/settings/application/settings_controller.dart';
import 'package:corazon_de_luz/features/settings/data/shared_preferences_settings_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
      systemNavigationBarColor: CorazonColors.paper,
      systemNavigationBarIconBrightness: Brightness.dark,
      systemNavigationBarDividerColor: Colors.transparent,
    ),
  );

  final preferences = await SharedPreferences.getInstance();
  final gameRepository = SharedPreferencesGameRepository(preferences);
  final settingsRepository = SharedPreferencesSettingsRepository(preferences);

  final campaignController = CampaignController(
    repository: gameRepository,
    levels: LevelCatalog.levels,
  );
  final settingsController = SettingsController(settingsRepository);

  await Future.wait<void>(<Future<void>>[
    campaignController.load(),
    settingsController.load(),
  ]);

  runApp(
    CorazonApp(
      campaignController: campaignController,
      settingsController: settingsController,
      gameRepository: gameRepository,
      levels: LevelCatalog.levels,
    ),
  );
}
