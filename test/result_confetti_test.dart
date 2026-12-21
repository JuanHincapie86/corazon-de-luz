import 'dart:ui' as ui;

import 'package:corazon_de_luz/core/theme/app_colors.dart';
import 'package:corazon_de_luz/features/game/data/level_catalog.dart';
import 'package:corazon_de_luz/features/game/domain/entities/level_result.dart';
import 'package:corazon_de_luz/features/game/presentation/widgets/game_result_overlay.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _overlay({required bool reduceMotion}) {
  final level = LevelCatalog.levels.first;
  return MaterialApp(
    home: Scaffold(
      body: GameResultOverlay(
        level: level,
        result: LevelResult(
          levelId: level.id,
          stars: 3,
          moves: 3,
          hintsUsed: 0,
          elapsedSeconds: 4,
          completedAt: DateTime(2026, 12, 21),
        ),
        accent: ValleAccents.forChapter(0),
        nextTitle: null,
        reduceMotion: reduceMotion,
        onPrimaryAction: () {},
        onReplay: () {},
        onLevels: () {},
      ),
    ),
  );
}

void main() {
  testWidgets('los papelillos de la celebración se dibujan', (tester) async {
    await tester.pumpWidget(_overlay(reduceMotion: false));
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump(const Duration(milliseconds: 1000));

    final finder = find.byKey(const ValueKey<String>('result-confetti'));
    expect(finder, findsOneWidget);
    final size = tester.getSize(finder);
    expect(size.width, greaterThan(0));
    expect(size.height, greaterThan(0));

    final custom = tester.widget<CustomPaint>(finder);
    final painted = await tester.runAsync(() async {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      custom.painter!.paint(canvas, const Size(390, 844));
      final image = await recorder.endRecording().toImage(390, 844);
      final bytes = (await image.toByteData(
        format: ui.ImageByteFormat.rawRgba,
      ))!.buffer.asUint8List();
      var count = 0;
      for (var i = 3; i < bytes.length; i += 4) {
        if (bytes[i] > 8) count++;
      }
      return count;
    });
    expect(painted, greaterThan(100));
  });

  testWidgets('sin movimiento no se dibujan papelillos', (tester) async {
    await tester.pumpWidget(_overlay(reduceMotion: true));
    await tester.pump();

    expect(find.byKey(const ValueKey<String>('result-confetti')), findsNothing);
  });
}
