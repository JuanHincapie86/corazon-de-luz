import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:lumen_puzzle/app/app.dart';
import 'package:lumen_puzzle/core/theme/app_colors.dart';
import 'package:lumen_puzzle/features/game/application/campaign_controller.dart';
import 'package:lumen_puzzle/features/game/data/level_catalog.dart';
import 'package:lumen_puzzle/features/game/data/shared_preferences_game_repository.dart';
import 'package:lumen_puzzle/features/settings/application/settings_controller.dart';
import 'package:lumen_puzzle/features/settings/data/shared_preferences_settings_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
      systemNavigationBarColor: LumenColors.night,
      systemNavigationBarIconBrightness: Brightness.light,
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
    LumenApp(
      campaignController: campaignController,
      settingsController: settingsController,
      gameRepository: gameRepository,
      levels: LevelCatalog.levels,
    ),
  );
}
