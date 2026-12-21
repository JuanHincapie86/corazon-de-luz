import 'package:flutter_test/flutter_test.dart';
import 'package:corazon_de_luz/features/game/application/campaign_controller.dart';
import 'package:corazon_de_luz/features/game/data/level_catalog.dart';
import 'package:corazon_de_luz/features/game/domain/entities/game_snapshot.dart';
import 'package:corazon_de_luz/features/game/domain/entities/level_progress.dart';
import 'package:corazon_de_luz/features/game/domain/entities/level_result.dart';

import '../../../helpers/fakes.dart';

LevelResult _result(
  int levelId, {
  int stars = 3,
  int moves = 5,
  int hints = 0,
  int seconds = 30,
  DateTime? at,
}) {
  return LevelResult(
    levelId: levelId,
    stars: stars,
    moves: moves,
    hintsUsed: hints,
    elapsedSeconds: seconds,
    completedAt: at ?? DateTime.utc(2026, 1, 1),
  );
}

void main() {
  late InMemoryGameRepository repository;
  late CampaignController controller;

  setUp(() async {
    repository = InMemoryGameRepository();
    controller = CampaignController(
      repository: repository,
      levels: LevelCatalog.levels,
    );
    await controller.load();
  });

  tearDown(() {
    controller.dispose();
  });

  group('carga y desbloqueos', () {
    test('sin progreso solo se desbloquea el primer nivel', () {
      expect(controller.isLoading, isFalse);
      expect(controller.completedCount, 0);
      expect(controller.totalLevels, 24);
      expect(controller.totalStars, 0);
      expect(controller.totalPossibleStars, 72);
      expect(controller.hasCompletedAll, isFalse);
      expect(controller.isUnlocked(1), isTrue);
      for (final level in LevelCatalog.levels.skip(1)) {
        expect(
          controller.isUnlocked(level.id),
          isFalse,
          reason: '#${level.id}',
        );
      }
      expect(controller.nextLevel?.id, 1);
      expect(controller.continueLevel?.id, 1);
      expect(controller.isUnlocked(999), isFalse);
    });

    test('carga el progreso existente del repositorio', () async {
      final at = DateTime.utc(2026, 2, 2);
      repository.progress = CampaignProgress(
        levels: <int, LevelProgress>{
          1: LevelProgress(
            levelId: 1,
            stars: 3,
            bestMoves: 3,
            bestTimeSeconds: 20,
            completedAt: at,
          ),
          2: LevelProgress(
            levelId: 2,
            stars: 2,
            bestMoves: 8,
            bestTimeSeconds: 45,
            completedAt: at,
          ),
        },
      );
      final fresh = CampaignController(
        repository: repository,
        levels: LevelCatalog.levels,
      );
      addTearDown(fresh.dispose);
      await fresh.load();

      expect(fresh.completedCount, 2);
      expect(fresh.totalStars, 5);
      expect(fresh.starsFor(1), 3);
      expect(fresh.starsFor(2), 2);
      expect(fresh.starsFor(3), 0);
      expect(fresh.isUnlocked(3), isTrue);
      expect(fresh.isUnlocked(4), isFalse);
      expect(fresh.nextLevel?.id, 3);
    });

    test(
      'un fallo de lectura deja la campaña vacía y expone el error',
      () async {
        repository.failProgressLoad = true;
        final fresh = CampaignController(
          repository: repository,
          levels: LevelCatalog.levels,
        );
        addTearDown(fresh.dispose);

        await fresh.load();
        expect(fresh.isLoading, isFalse);
        expect(fresh.completedCount, 0);
        expect(fresh.loadError, isNotNull);
        expect(fresh.nextLevel?.id, 1);
      },
    );
  });

  group('completar niveles', () {
    test('completar el primer nivel desbloquea el segundo', () async {
      await controller.completeLevel(_result(1, stars: 3, moves: 3));

      expect(controller.completedCount, 1);
      expect(controller.totalStars, 3);
      expect(controller.isCompleted(1), isTrue);
      expect(controller.isUnlocked(2), isTrue);
      expect(controller.isUnlocked(3), isFalse);
      expect(controller.nextLevel?.id, 2);
      expect(controller.continueLevel?.id, 2);
      expect(repository.progress.completedCount, 1);
      expect(repository.savedProgress, hasLength(1));
    });

    test('conserva los mejores récords al repetir un nivel', () async {
      final day1 = DateTime.utc(2026, 1, 1);
      final day2 = DateTime.utc(2026, 1, 2);
      final day3 = DateTime.utc(2026, 1, 3);

      await controller.completeLevel(
        _result(1, stars: 2, moves: 9, seconds: 50, at: day1),
      );
      await controller.completeLevel(
        _result(1, stars: 1, moves: 4, seconds: 20, at: day2),
      );
      var progress = controller.progressFor(1)!;
      expect(progress.stars, 2);
      expect(progress.bestMoves, 4);
      expect(progress.bestTimeSeconds, 20);
      expect(progress.completedAt, day2);

      await controller.completeLevel(
        _result(1, stars: 3, moves: 12, seconds: 30, at: day3),
      );
      progress = controller.progressFor(1)!;
      expect(progress.stars, 3);
      expect(progress.bestMoves, 4);
      expect(progress.bestTimeSeconds, 20);
      expect(progress.completedAt, day3);
      expect(controller.totalStars, 3);
      expect(repository.savedProgress, hasLength(3));
    });

    test('un fallo al guardar no revierte el progreso en memoria', () async {
      repository.failProgressSave = true;
      await controller.completeLevel(_result(1, stars: 2));

      expect(controller.completedCount, 1);
      expect(controller.totalStars, 2);
      expect(controller.loadError, isNotNull);
    });

    test('completar los 24 niveles termina la campaña', () async {
      for (final level in LevelCatalog.levels) {
        await controller.completeLevel(
          _result(level.id, stars: 3, moves: level.parMoves),
        );
      }

      expect(controller.hasCompletedAll, isTrue);
      expect(controller.completedCount, 24);
      expect(controller.totalStars, 72);
      expect(controller.nextLevel, isNull);
      expect(controller.continueLevel, isNull);
    });
  });

  group('reinicio', () {
    test('borra el progreso y las partidas en curso', () async {
      await controller.completeLevel(_result(1, stars: 3));
      await controller.completeLevel(_result(2, stars: 2));
      repository.snapshots[3] = const GameSnapshot(
        levelId: 3,
        rotations: <int>[0, 1],
        moves: 1,
        hintsUsed: 0,
        elapsedSeconds: 5,
      );

      await controller.resetProgress();

      expect(controller.completedCount, 0);
      expect(controller.totalStars, 0);
      expect(controller.isUnlocked(1), isTrue);
      expect(controller.isUnlocked(2), isFalse);
      expect(controller.nextLevel?.id, 1);
      expect(repository.progress.completedCount, 0);
      expect(repository.snapshots, isEmpty);
      expect(repository.clearAllSnapshotsCalls, 1);
    });
  });
}
