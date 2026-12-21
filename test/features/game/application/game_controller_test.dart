import 'package:flutter_test/flutter_test.dart';
import 'package:corazon_de_luz/features/game/application/game_controller.dart';
import 'package:corazon_de_luz/features/game/data/level_catalog.dart';
import 'package:corazon_de_luz/features/game/domain/entities/game_snapshot.dart';
import 'package:corazon_de_luz/features/game/domain/entities/level.dart';
import 'package:corazon_de_luz/features/game/domain/entities/level_result.dart';

import '../../../helpers/fakes.dart';

void main() {
  late InMemoryGameRepository repository;
  late List<LevelResult> solvedResults;
  late GameController controller;
  final fixedNow = DateTime.utc(2026, 3, 1, 12);

  Future<GameController> createController(
    Level level, {
    InMemoryGameRepository? repo,
  }) async {
    final game = GameController(
      level: level,
      repository: repo ?? repository,
      onSolved: solvedResults.add,
      clock: () => fixedNow,
    );
    await game.initialize();
    return game;
  }

  void solveWithReferenceTaps(GameController game) {
    final level = game.level;
    for (var index = 0; index < level.cellCount; index++) {
      if (game.isSolved) break;
      if (!game.isRotatableAt(index)) continue;
      var guard = 0;
      while (!game.isSolved &&
          game.tiles[index].rotation != level.solutionTiles[index].rotation &&
          guard < 4) {
        expect(game.rotateAt(index), isTrue);
        guard++;
      }
    }
  }

  setUp(() async {
    repository = InMemoryGameRepository();
    solvedResults = <LevelResult>[];
    controller = await createController(LevelCatalog.levels.first);
  });

  tearDown(() {
    controller.dispose();
  });

  group('inicialización', () {
    test('empieza en el tablero inicial, sin movimientos ni historial', () {
      expect(controller.status, GameStatus.playing);
      expect(controller.isReady, isTrue);
      expect(controller.isSolved, isFalse);
      expect(controller.tiles, controller.level.initialTiles);
      expect(controller.turns, [
        for (final tile in controller.level.initialTiles) tile.rotation,
      ]);
      expect(controller.moves, 0);
      expect(controller.hintsUsed, 0);
      expect(controller.hintsRemaining, controller.level.hintLimit);
      expect(controller.elapsedSeconds, 0);
      expect(controller.canUndo, isFalse);
      expect(controller.lastResult, isNull);
      expect(controller.hintedTileIndex, isNull);
    });

    test('carga una partida en curso válida desde el repositorio', () async {
      final level = LevelCatalog.levels[1];
      final firstRotatable = level.initialTiles.indexWhere(
        (tile) => tile.isRotatable,
      );
      final rotations = [for (final tile in level.initialTiles) tile.rotation];
      rotations[firstRotatable] = (rotations[firstRotatable] + 1) % 4;
      repository.snapshots[level.id] = GameSnapshot(
        levelId: level.id,
        rotations: rotations,
        moves: 4,
        hintsUsed: 1,
        elapsedSeconds: 52,
      );

      final restored = await createController(level);
      addTearDown(restored.dispose);

      expect(restored.status, GameStatus.playing);
      expect(restored.moves, 4);
      expect(restored.hintsUsed, 1);
      expect(restored.hintsRemaining, level.hintLimit - 1);
      expect(restored.elapsedSeconds, 52);
      expect(restored.elapsedListenable.value, 52);
      expect(
        restored.tiles[firstRotatable].rotation,
        rotations[firstRotatable],
      );
      expect(restored.turns[firstRotatable], rotations[firstRotatable]);
      expect(restored.canUndo, isFalse);
    });

    test('ignora un snapshot inválido y empieza limpio', () async {
      final level = LevelCatalog.levels.first;
      repository.snapshots[level.id] = GameSnapshot(
        levelId: level.id,
        rotations: List<int>.filled(level.cellCount, 0),
        moves: 5,
        hintsUsed: 1,
        elapsedSeconds: 40,
      );

      final restored = await createController(level);
      addTearDown(restored.dispose);
      expect(restored.moves, 0);
      expect(restored.elapsedSeconds, 0);
      expect(restored.tiles, level.initialTiles);
    });

    test('ignora un snapshot de una partida ya resuelta', () async {
      final level = LevelCatalog.levels.first;
      repository.snapshots[level.id] = GameSnapshot(
        levelId: level.id,
        rotations: [for (final tile in level.solutionTiles) tile.rotation],
        moves: level.parMoves,
        hintsUsed: 0,
        elapsedSeconds: 12,
      );

      final restored = await createController(level);
      addTearDown(restored.dispose);
      expect(restored.moves, 0);
      expect(restored.isSolved, isFalse);
      expect(restored.tiles, level.initialTiles);
    });
  });

  group('giros', () {
    test('girar un conducto suma un movimiento y permite deshacer', () {
      final level = controller.level;
      final index = level.initialTiles.indexWhere((tile) => tile.isRotatable);
      final before = controller.tiles[index];

      expect(controller.rotateAt(index), isTrue);
      expect(controller.tiles[index], before.rotated());
      expect(controller.turns[index], before.rotation + 1);
      expect(controller.moves, 1);
      expect(controller.canUndo, isTrue);
      expect(controller.hintedTileIndex, isNull);

      expect(controller.undo(), isTrue);
      expect(controller.tiles[index], before);
      expect(controller.turns[index], before.rotation);
      expect(controller.moves, 0);
      expect(controller.canUndo, isFalse);
      expect(controller.undo(), isFalse);
    });

    test('la fuente y los faroles no giran', () async {
      final level = controller.level;
      final sourceIndex = level.initialTiles.indexWhere(
        (tile) => tile.isSource,
      );
      final bulbIndex = level.initialTiles.indexWhere((tile) => tile.isBulb);
      final emptyIndex = level.initialTiles.indexWhere((tile) => tile.isEmpty);

      expect(controller.isRotatableAt(sourceIndex), isFalse);
      expect(controller.isRotatableAt(bulbIndex), isFalse);
      if (emptyIndex >= 0) {
        expect(controller.isRotatableAt(emptyIndex), isFalse);
      }
      expect(controller.rotateAt(sourceIndex), isFalse);
      expect(controller.rotateAt(bulbIndex), isFalse);
      expect(controller.rotateAt(-1), isFalse);
      expect(controller.rotateAt(level.cellCount), isFalse);
      expect(controller.moves, 0);
    });

    test('deshacer varios giros restaura el estado anterior', () {
      final level = controller.level;
      final indices = [
        for (var i = 0; i < level.cellCount; i++)
          if (level.initialTiles[i].isRotatable) i,
      ];
      final first = indices.first;

      controller.rotateAt(first);
      controller.rotateAt(first);
      controller.rotateAt(first);
      expect(controller.moves, 3);

      controller.undo();
      controller.undo();
      expect(controller.moves, 1);
      expect(
        controller.tiles[first].rotation,
        (level.initialTiles[first].rotation + 1) % 4,
      );
      controller.undo();
      expect(controller.tiles[first], level.initialTiles[first]);
      expect(controller.canUndo, isFalse);
    });
  });

  group('solución', () {
    test(
      'resolver el nivel lo marca como completado y avisa una sola vez',
      () async {
        final level = controller.level;
        solveWithReferenceTaps(controller);
        await controller.settle();

        expect(controller.isSolved, isTrue);
        expect(controller.lastResult, isNotNull);
        final result = controller.lastResult!;
        expect(result.levelId, level.id);
        expect(result.stars, 3);
        expect(result.hintsUsed, 0);
        expect(result.completedAt, fixedNow);
        expect(result.moves, controller.moves);
        expect(result.elapsedSeconds, controller.elapsedSeconds);
        expect(solvedResults, hasLength(1));
        expect(solvedResults.single, same(result));
        expect(controller.canUndo, isFalse);
        expect(controller.canRequestHint, isFalse);
        expect(repository.snapshots.containsKey(level.id), isFalse);

        // Tras resolver, las piezas ya no responden y no se vuelve a notificar.
        final rotatable = level.initialTiles.indexWhere(
          (tile) => tile.isRotatable,
        );
        expect(controller.rotateAt(rotatable), isFalse);
        expect(controller.requestHint(), isFalse);
        expect(solvedResults, hasLength(1));
      },
    );

    test(
      'con tres pistas se resuelve el tutorial pero solo con dos estrellas',
      () async {
        final level = controller.level;
        expect(level.parMoves, 3, reason: 'El tutorial debe costar tres giros');
        expect(level.hintLimit, 3);

        expect(controller.requestHint(), isTrue);
        expect(controller.hintsUsed, 1);
        expect(controller.moves, 1);
        expect(controller.hintedTileIndex, isNotNull);
        expect(controller.hintsRemaining, 2);

        expect(controller.requestHint(), isTrue);
        expect(controller.requestHint(), isTrue);
        await controller.settle();

        expect(controller.isSolved, isTrue);
        expect(controller.hintsUsed, 3);
        expect(controller.hintsRemaining, 0);
        expect(controller.lastResult, isNotNull);
        expect(controller.lastResult!.stars, 2);
        expect(controller.lastResult!.hintsUsed, 3);
        expect(solvedResults, hasLength(1));
      },
    );

    test('las pistas se agotan y no se pueden pedir más', () async {
      final game = await createController(LevelCatalog.levels[1]);
      addTearDown(game.dispose);
      expect(game.level.hintLimit, 3);

      expect(game.requestHint(), isTrue);
      expect(game.requestHint(), isTrue);
      expect(game.requestHint(), isTrue);
      expect(game.hintsRemaining, 0);
      expect(game.canRequestHint, isFalse);
      expect(game.requestHint(), isFalse);
      expect(game.moves, 3);
      expect(game.hintsUsed, 3);
      expect(game.isSolved, isFalse);
      await game.settle();
    });

    test('deshacer una pista devuelve la pista y el giro', () async {
      final game = await createController(LevelCatalog.levels[1]);
      addTearDown(game.dispose);
      final level = game.level;

      expect(game.requestHint(), isTrue);
      expect(game.hintsUsed, 1);
      expect(game.hintedTileIndex, isNotNull);
      final hinted = game.hintedTileIndex!;

      expect(game.undo(), isTrue);
      expect(game.hintsUsed, 0);
      expect(game.hintsRemaining, level.hintLimit);
      expect(game.moves, 0);
      expect(game.hintedTileIndex, isNull);
      expect(game.tiles[hinted], level.initialTiles[hinted]);
      await game.settle();
      expect(repository.snapshots.containsKey(level.id), isFalse);
    });

    test('reiniciar restaura el tablero y conserva el progreso externo', () {
      final level = controller.level;
      final rotatable = level.initialTiles.indexWhere(
        (tile) => tile.isRotatable,
      );
      final epochBefore = controller.boardEpoch;

      controller.rotateAt(rotatable);
      controller.tickSecond();
      controller.requestHint();
      expect(controller.moves, 2);
      expect(controller.elapsedSeconds, 1);

      controller.restart();

      expect(controller.status, GameStatus.playing);
      expect(controller.isSolved, isFalse);
      expect(controller.lastResult, isNull);
      expect(controller.moves, 0);
      expect(controller.hintsUsed, 0);
      expect(controller.elapsedSeconds, 0);
      expect(controller.elapsedListenable.value, 0);
      expect(controller.tiles, level.initialTiles);
      expect(controller.turns, [
        for (final tile in level.initialTiles) tile.rotation,
      ]);
      expect(controller.canUndo, isFalse);
      expect(controller.hintedTileIndex, isNull);
      expect(controller.boardEpoch, epochBefore + 1);
    });

    test('se puede volver a jugar un nivel ya resuelto', () async {
      solveWithReferenceTaps(controller);
      expect(controller.isSolved, isTrue);

      controller.restart();
      expect(controller.status, GameStatus.playing);
      expect(controller.lastResult, isNull);
      expect(controller.tiles, controller.level.initialTiles);

      solveWithReferenceTaps(controller);
      expect(controller.isSolved, isTrue);
      expect(solvedResults, hasLength(2));
    });
  });

  group('tiempo y persistencia', () {
    test('el reloj avanza, se pausa y se reanuda', () {
      final notifications = <int>[];
      controller.elapsedListenable.addListener(() {
        notifications.add(controller.elapsedListenable.value);
      });

      controller.tickSecond();
      controller.tickSecond();
      expect(controller.elapsedSeconds, 2);
      expect(notifications, <int>[1, 2]);

      controller.pause();
      controller.tickSecond();
      expect(controller.elapsedSeconds, 2);
      expect(controller.isPaused, isTrue);

      controller.resume();
      controller.tickSecond();
      expect(controller.elapsedSeconds, 3);
      expect(controller.isPaused, isFalse);
    });

    test(
      'guardar y restaurar una partida en curso conserva todo el estado',
      () async {
        final level = LevelCatalog.levels[2];
        final game = await createController(level);
        final rotatable = level.initialTiles.indexWhere(
          (tile) => tile.isRotatable,
        );

        game.rotateAt(rotatable);
        game.tickSecond();
        game.tickSecond();
        game.tickSecond();
        game.pause();
        await game.settle();

        final saved = repository.snapshots[level.id];
        expect(saved, isNotNull);
        expect(saved!.moves, 1);
        expect(saved.elapsedSeconds, 3);
        expect(saved.rotations[rotatable], game.tiles[rotatable].rotation);
        expect(repository.savedSnapshots, isNotEmpty);

        game.dispose();
        await Future<void>.delayed(Duration.zero);

        final restored = await createController(level);
        addTearDown(restored.dispose);
        expect(restored.moves, 1);
        expect(restored.elapsedSeconds, 3);
        expect(restored.tiles[rotatable].rotation, saved.rotations[rotatable]);
        expect(restored.turns[rotatable], saved.rotations[rotatable]);
      },
    );

    test('volver al estado inicial elimina el snapshot en curso', () async {
      final level = controller.level;
      final rotatable = level.initialTiles.indexWhere(
        (tile) => tile.isRotatable,
      );

      controller.rotateAt(rotatable);
      await controller.settle();
      expect(repository.snapshots.containsKey(level.id), isTrue);

      controller.undo();
      await controller.settle();
      expect(repository.snapshots.containsKey(level.id), isFalse);
    });

    test(
      'guarda el tiempo transcurrido cada diez segundos si hay movimientos',
      () async {
        final level = controller.level;
        final rotatable = level.initialTiles.indexWhere(
          (tile) => tile.isRotatable,
        );
        controller.rotateAt(rotatable);

        for (var i = 0; i < 9; i++) {
          controller.tickSecond();
        }
        expect(controller.elapsedSeconds, 9);
        controller.tickSecond();
        await controller.settle();

        expect(repository.snapshots[level.id]!.elapsedSeconds, 10);
        expect(repository.snapshots[level.id]!.moves, 1);

        controller.tickSecond();
        controller.pause();
        await controller.settle();
        expect(repository.snapshots[level.id]!.elapsedSeconds, 11);
      },
    );
  });
}
