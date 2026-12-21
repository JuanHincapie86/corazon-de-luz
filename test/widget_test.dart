import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:lumen_puzzle/app/app.dart';
import 'package:lumen_puzzle/core/theme/app_theme.dart';
import 'package:lumen_puzzle/features/game/application/campaign_controller.dart';
import 'package:lumen_puzzle/features/game/data/level_catalog.dart';
import 'package:lumen_puzzle/features/game/data/shared_preferences_game_repository.dart';
import 'package:lumen_puzzle/features/game/domain/entities/level.dart';
import 'package:lumen_puzzle/features/game/domain/repositories/game_repository.dart';
import 'package:lumen_puzzle/features/game/presentation/screens/game_screen.dart';
import 'package:lumen_puzzle/features/game/presentation/widgets/game_board.dart';
import 'package:lumen_puzzle/features/game/presentation/widgets/puzzle_tile.dart';
import 'package:lumen_puzzle/features/settings/application/settings_controller.dart';
import 'package:lumen_puzzle/features/settings/data/shared_preferences_settings_repository.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/fakes.dart';

class _Harness {
  _Harness({
    required this.campaign,
    required this.settings,
    required this.gameRepository,
  });

  final CampaignController campaign;
  final SettingsController settings;
  final SharedPreferencesGameRepository gameRepository;
}

Future<_Harness> _pumpApp(
  WidgetTester tester, {
  Size size = const Size(390, 844),
  Map<String, Object> initialPreferences = const <String, Object>{},
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  SharedPreferences.setMockInitialValues(initialPreferences);
  final preferences = await SharedPreferences.getInstance();
  final gameRepository = SharedPreferencesGameRepository(preferences);
  final settingsRepository = SharedPreferencesSettingsRepository(preferences);
  final campaign = CampaignController(
    repository: gameRepository,
    levels: LevelCatalog.levels,
  );
  final settings = SettingsController(settingsRepository);
  await Future.wait<void>(<Future<void>>[campaign.load(), settings.load()]);

  await tester.pumpWidget(
    LumenApp(
      campaignController: campaign,
      settingsController: settings,
      gameRepository: gameRepository,
      levels: LevelCatalog.levels,
    ),
  );
  await tester.pump(const Duration(milliseconds: 1300));
  return _Harness(
    campaign: campaign,
    settings: settings,
    gameRepository: gameRepository,
  );
}

Future<void> _pumpRoute(WidgetTester tester) async {
  await tester.pump(const Duration(milliseconds: 250));
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump(const Duration(milliseconds: 100));
}

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pump(const Duration(milliseconds: 80));
  await tester.tap(finder);
  await tester.pump(const Duration(milliseconds: 60));
}

Future<void> _solveCurrentLevel(WidgetTester tester, Level level) async {
  final tilesFinder = find.byType(PuzzleTile);
  final nonEmpty = <int>[
    for (var index = 0; index < level.cellCount; index++)
      if (!level.initialTiles[index].isEmpty) index,
  ];
  expect(tilesFinder, findsNWidgets(nonEmpty.length));

  for (var order = 0; order < nonEmpty.length; order++) {
    final cellIndex = nonEmpty[order];
    final initial = level.initialTiles[cellIndex];
    if (!initial.isRotatable) continue;
    final steps =
        (level.solutionTiles[cellIndex].rotation - initial.rotation) % 4;
    for (var turn = 0; turn < steps; turn++) {
      await tester.tap(tilesFinder.at(order));
      await tester.pump(const Duration(milliseconds: 50));
    }
  }
  // Deja terminar la animación de giro, la celebración y su retardo.
  await tester.pump(const Duration(milliseconds: 700));
  await tester.pump(const Duration(milliseconds: 850));
  await tester.pump(const Duration(milliseconds: 100));
}

void main() {
  testWidgets('la portada muestra la propuesta, el siguiente nivel y la CTA', (
    tester,
  ) async {
    await _pumpApp(tester);

    expect(find.text('LUMEN'), findsOneWidget);
    expect(find.text('Teje luz'), findsOneWidget);
    expect(find.text('en la noche.'), findsOneWidget);
    expect(find.text('SIGUIENTE DESTELLO'), findsOneWidget);
    expect(find.text('Primer destello'), findsOneWidget);
    expect(find.text('Comenzar'), findsOneWidget);
    expect(find.text('0 / 24'), findsOneWidget);
    expect(find.byIcon(Icons.help_outline_rounded), findsOneWidget);
    expect(find.byIcon(Icons.tune_rounded), findsOneWidget);
    _expectNoException(tester);
  });

  testWidgets(
    'el tutorial se resuelve, celebra y desbloquea el siguiente nivel',
    (tester) async {
      final harness = await _pumpApp(tester);
      final firstLevel = LevelCatalog.levels.first;

      await _tapVisible(tester, find.text('Comenzar'));
      await _pumpRoute(tester);

      expect(find.byType(GameBoard), findsOneWidget);
      expect(find.textContaining('Primer destello'), findsOneWidget);
      expect(find.text('Deshacer'), findsOneWidget);
      expect(find.text('Pista'), findsOneWidget);
      expect(find.text('Reiniciar'), findsOneWidget);
      expect(harness.campaign.completedCount, 0);

      await _solveCurrentLevel(tester, firstLevel);

      // La campaña se actualiza en cuanto se resuelve.
      expect(harness.campaign.completedCount, 1);
      expect(harness.campaign.starsFor(firstLevel.id), 3);
      expect(harness.campaign.isUnlocked(2), isTrue);

      // La celebración aparece con retardo y botones de acción.
      expect(find.text('CONSTELACIÓN COMPLETADA'), findsOneWidget);
      expect(find.text('Luz perfecta'), findsOneWidget);
      expect(find.text('Siguiente constelación'), findsOneWidget);
      expect(find.text('Repetir'), findsOneWidget);
      expect(find.text('Niveles'), findsOneWidget);

      await _tapVisible(tester, find.text('Siguiente constelación'));
      await _pumpRoute(tester);

      expect(find.byType(GameBoard), findsOneWidget);
      expect(find.textContaining('Luciérnaga'), findsOneWidget);
      expect(find.text('Siguiente constelación'), findsNothing);
      _expectNoException(tester);
    },
  );

  testWidgets('el mapa muestra los cuatro capítulos y los niveles bloqueados', (
    tester,
  ) async {
    await _pumpApp(tester);

    await _tapVisible(tester, find.text('Explorar las 24 constelaciones'));
    await _pumpRoute(tester);

    expect(find.text('Constelaciones'), findsOneWidget);
    expect(find.text('El despertar'), findsOneWidget);
    expect(find.text('Ríos de luz'), findsOneWidget);
    expect(find.text('Ecos de cristal'), findsOneWidget);
    expect(find.text('Corazón del cielo'), findsNWidgets(2));
    expect(find.text('Cada estrella cuenta. Ve a tu ritmo.'), findsOneWidget);
    expect(find.text('0 de 24 constelaciones encendidas'), findsOneWidget);
    // 23 niveles bloqueados (todos menos el primero) y una tarjeta «Siguiente».
    expect(find.text('Bloqueado'), findsNWidgets(23));
    expect(find.text('Siguiente'), findsOneWidget);
    _expectNoException(tester);
  });

  testWidgets('los ajustes cambian el háptico y se cierran limpiamente', (
    tester,
  ) async {
    final harness = await _pumpApp(tester);
    expect(harness.settings.hapticsEnabled, isTrue);

    await tester.tap(find.byTooltip('Ajustes'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Ajustes'), findsOneWidget);
    expect(find.text('Vibración'), findsOneWidget);
    expect(find.text('Movimiento ambiental'), findsOneWidget);

    await tester.tap(find.byType(Switch).first);
    await tester.pump(const Duration(milliseconds: 200));
    expect(harness.settings.hapticsEnabled, isFalse);

    await tester.tap(find.byTooltip('Cerrar'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 80));
    await tester.pump(const Duration(milliseconds: 80));
    expect(find.text('Ajustes'), findsNothing);
    _expectNoException(tester);
  });

  testWidgets('la ayuda explica los tres pasos y se puede cerrar', (
    tester,
  ) async {
    await _pumpApp(tester);

    await tester.tap(find.byTooltip('Cómo jugar'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Cómo jugar'), findsWidgets);
    expect(find.text('Gira los conductos'), findsOneWidget);
    expect(find.text('Lleva la luz a cada farol'), findsOneWidget);
    expect(find.text('Pule tu constelación'), findsOneWidget);

    await _tapVisible(tester, find.text('Entendido'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 80));
    await tester.pump(const Duration(milliseconds: 80));
    expect(find.text('Gira los conductos'), findsNothing);
    _expectNoException(tester);
  });

  testWidgets('la portada y el juego caben en una pantalla pequeña de 320 px', (
    tester,
  ) async {
    await _pumpApp(tester, size: const Size(320, 640));

    expect(find.text('Teje luz'), findsOneWidget);
    _expectNoException(tester);

    await _tapVisible(tester, find.text('Comenzar'));
    await _pumpRoute(tester);

    expect(find.byType(GameBoard), findsOneWidget);
    expect(find.textContaining('Primer destello'), findsOneWidget);
    _expectNoException(tester);
  });

  testWidgets('en escritorio un nivel grande cabe centrado y sin recortes', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 960);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final repository = InMemoryGameRepository();
    final campaign = CampaignController(
      repository: repository,
      levels: LevelCatalog.levels,
    );
    final settings = SettingsController(InMemorySettingsRepository());
    await Future.wait<void>(<Future<void>>[campaign.load(), settings.load()]);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<GameRepository>.value(value: repository),
          ChangeNotifierProvider<CampaignController>.value(value: campaign),
          ChangeNotifierProvider<SettingsController>.value(value: settings),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.dark,
          home: GameScreen(level: LevelCatalog.byId(18)),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(GameBoard), findsOneWidget);
    final title = find.textContaining('Catedral de hielo');
    expect(title, findsOneWidget);
    // La cabecera debe quedar cerca del borde superior, no desplazada por un
    // cálculo de altura intrínseca enorme (regresión de SliverFillRemaining).
    expect(tester.getRect(title).top, lessThan(150));

    final board = tester.getRect(find.byType(GameBoard));
    final restart = tester.getRect(find.text('Reiniciar'));
    expect(board.top, greaterThan(tester.getRect(title).bottom));
    expect(restart.bottom, lessThan(960));
    _expectNoException(tester);
  });

  testWidgets('las piezas también se giran con el teclado', (tester) async {
    await _pumpApp(tester);
    await _tapVisible(tester, find.text('Comenzar'));
    await _pumpRoute(tester);

    PuzzleTile? focusedTile;
    for (var step = 0; step < 24 && focusedTile == null; step++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump(const Duration(milliseconds: 30));
      final focusContext = FocusManager.instance.primaryFocus?.context;
      final tile = focusContext?.findAncestorWidgetOfExactType<PuzzleTile>();
      if (tile != null && tile.canRotate) {
        focusedTile = tile;
      }
    }
    expect(
      focusedTile,
      isNotNull,
      reason: 'Tab debe llegar a una pieza giratoria',
    );

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump(const Duration(milliseconds: 120));

    final moved = tester.widget<PuzzleTile>(find.byKey(focusedTile!.key!));
    expect(moved.turns, focusedTile.turns + 1);
    _expectNoException(tester);
  });
}

void _expectNoException(WidgetTester tester) {
  final error = tester.takeException();
  if (error != null) {
    debugPrint('Excepción de framework capturada: $error');
    if (error is FlutterError) debugPrint(error.toStringDeep());
  }
  expect(error, isNull);
}
