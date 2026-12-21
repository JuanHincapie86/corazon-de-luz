import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_theme.dart';
import '../features/game/application/campaign_controller.dart';
import '../features/game/domain/entities/level.dart';
import '../features/game/domain/repositories/game_repository.dart';
import '../features/home/presentation/screens/home_screen.dart';
import '../features/settings/application/settings_controller.dart';
import 'lumen_backdrop.dart';

/// Raíz de la aplicación: inyección de dependencias, tema y navegación.
class LumenApp extends StatelessWidget {
  const LumenApp({
    super.key,
    required this.campaignController,
    required this.settingsController,
    required this.gameRepository,
    required this.levels,
  });

  final CampaignController campaignController;
  final SettingsController settingsController;
  final GameRepository gameRepository;
  final List<Level> levels;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<GameRepository>.value(value: gameRepository),
        Provider<List<Level>>.value(value: levels),
        ChangeNotifierProvider<CampaignController>.value(
          value: campaignController,
        ),
        ChangeNotifierProvider<SettingsController>.value(
          value: settingsController,
        ),
      ],
      child: MaterialApp(
        title: 'Lumen',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.dark,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.dark,
        scrollBehavior: const LumenScrollBehavior(),
        home: const HomeScreen(),
        builder: (context, child) =>
            LumenBackdrop(child: child ?? const SizedBox.shrink()),
      ),
    );
  }
}

/// Permite arrastrar con el ratón en web y escritorio, como en una tableta.
class LumenScrollBehavior extends MaterialScrollBehavior {
  const LumenScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => <PointerDeviceKind>{
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.trackpad,
    PointerDeviceKind.stylus,
    PointerDeviceKind.invertedStylus,
  };
}
