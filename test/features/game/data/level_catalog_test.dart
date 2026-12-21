import 'package:flutter_test/flutter_test.dart';
import 'package:corazon_de_luz/features/game/data/level_blueprints.dart';
import 'package:corazon_de_luz/features/game/data/level_catalog.dart';
import 'package:corazon_de_luz/features/game/domain/entities/level.dart';
import 'package:corazon_de_luz/features/game/domain/entities/tile.dart';
import 'package:corazon_de_luz/features/game/domain/services/hint_finder.dart';
import 'package:corazon_de_luz/features/game/domain/services/light_network.dart';
import 'package:corazon_de_luz/features/game/domain/services/star_rating.dart';

int _distanceToReference(Level level, List<Tile> tiles) {
  var distance = 0;
  for (var index = 0; index < tiles.length; index++) {
    if (!tiles[index].isRotatable) continue;
    distance +=
        (level.solutionTiles[index].rotation - tiles[index].rotation) % 4;
  }
  return distance;
}

LevelBlueprint _validBlueprint() => const LevelBlueprint(
  id: 900,
  chapter: 0,
  title: 'Prueba',
  width: 2,
  height: 2,
  parMoves: 1,
  initial: <String>['S1 L1', '. B0'],
  solution: <String>['S1 L2', '. B0'],
);

void main() {
  group('LevelCatalog', () {
    test('contiene 24 niveles repartidos en 4 capítulos de 6', () {
      expect(LevelCatalog.levels, hasLength(24));
      expect(LevelCatalog.chapters, hasLength(4));
      for (final chapter in LevelCatalog.chapters) {
        expect(chapter.levels, hasLength(6));
        for (final level in chapter.levels) {
          expect(level.chapter, chapter.index);
        }
      }
      expect(LevelCatalog.totalStars, 72);
    });

    test('los identificadores son secuenciales y los títulos únicos', () {
      final ids = LevelCatalog.levels.map((level) => level.id).toList();
      expect(ids, List<int>.generate(24, (index) => index + 1));
      final titles = LevelCatalog.levels.map((level) => level.title).toSet();
      expect(titles, hasLength(LevelCatalog.levels.length));
      for (final level in LevelCatalog.levels) {
        expect(level.title.trim(), isNotEmpty);
        expect(level.width, greaterThanOrEqualTo(3));
        expect(level.height, greaterThanOrEqualTo(3));
        expect(level.parMoves, greaterThan(0));
      }
    });

    test('cada nivel tiene fuente, faroles y piezas giratorias', () {
      for (final level in LevelCatalog.levels) {
        expect(
          level.sourceCount,
          greaterThanOrEqualTo(1),
          reason: '#${level.id}',
        );
        expect(
          level.bulbCount,
          greaterThanOrEqualTo(1),
          reason: '#${level.id}',
        );
        expect(
          level.rotatableCount,
          greaterThanOrEqualTo(3),
          reason: '#${level.id}',
        );
        expect(level.initialTiles, hasLength(level.cellCount));
        expect(level.solutionTiles, hasLength(level.cellCount));
      }
    });

    test('la solución de referencia enciende todos los faroles', () {
      for (final level in LevelCatalog.levels) {
        final flow = LightNetwork.propagate(
          width: level.width,
          height: level.height,
          tiles: level.solutionTiles,
        );
        expect(flow.isSolved, isTrue, reason: 'Nivel ${level.id}');
        expect(flow.litBulbs, hasLength(level.bulbCount));
      }
    });

    test('ningún nivel empieza ya resuelto', () {
      for (final level in LevelCatalog.levels) {
        final flow = LightNetwork.propagate(
          width: level.width,
          height: level.height,
          tiles: level.initialTiles,
        );
        expect(flow.isSolved, isFalse, reason: 'Nivel ${level.id}');
      }
    });

    test(
      'fuente y faroles mantienen su orientación entre inicio y solución',
      () {
        for (final level in LevelCatalog.levels) {
          for (var index = 0; index < level.cellCount; index++) {
            final start = level.initialTiles[index];
            final target = level.solutionTiles[index];
            expect(
              start.type,
              target.type,
              reason: 'Nivel ${level.id} celda $index',
            );
            if (!start.isRotatable) {
              expect(
                start.rotation,
                target.rotation,
                reason: 'Nivel ${level.id} celda $index',
              );
            }
          }
        }
      },
    );

    test('todas las piezas giratorias empiezan desalineadas', () {
      for (final level in LevelCatalog.levels) {
        for (var index = 0; index < level.cellCount; index++) {
          final start = level.initialTiles[index];
          if (!start.isRotatable) continue;
          expect(
            start.rotation,
            isNot(level.solutionTiles[index].rotation),
            reason: 'Nivel ${level.id} celda $index',
          );
        }
      }
    });

    test('el par coincide con los giros de la solución de referencia', () {
      for (final level in LevelCatalog.levels) {
        var moves = 0;
        final tiles = List<Tile>.of(level.initialTiles);
        for (var index = 0; index < level.cellCount; index++) {
          if (!level.initialTiles[index].isRotatable) continue;
          final steps =
              (level.solutionTiles[index].rotation -
                  level.initialTiles[index].rotation) %
              4;
          expect(steps, inInclusiveRange(1, 3));
          moves += steps;
          for (var turn = 0; turn < steps; turn++) {
            tiles[index] = tiles[index].rotated();
          }
        }
        expect(tiles, level.solutionTiles, reason: 'Nivel ${level.id}');
        expect(moves, level.parMoves, reason: 'Nivel ${level.id}');
        expect(
          LightNetwork.isSolved(
            width: level.width,
            height: level.height,
            tiles: tiles,
          ),
          isTrue,
        );
        expect(
          StarRating.calculate(
            moves: moves,
            parMoves: level.parMoves,
            hintsUsed: 0,
          ),
          3,
        );
      }
    });

    test('las pistas siempre acercan a la solución de referencia', () {
      for (final level in LevelCatalog.levels) {
        var tiles = List<Tile>.of(level.initialTiles);
        var distance = _distanceToReference(level, tiles);
        expect(distance, level.parMoves, reason: 'Nivel ${level.id}');
        var hints = 0;
        while (distance > 0) {
          final index = HintFinder.nextTileIndex(level: level, tiles: tiles);
          expect(index, isNotNull, reason: 'Nivel ${level.id}');
          final before = _distanceToReference(level, tiles);
          tiles = List<Tile>.of(tiles)..[index!] = tiles[index].rotated();
          final after = _distanceToReference(level, tiles);
          expect(after, before - 1, reason: 'Nivel ${level.id}');
          distance = after;
          hints++;
          expect(hints, lessThanOrEqualTo(level.parMoves));
        }
        expect(tiles, level.solutionTiles);
        expect(HintFinder.nextTileIndex(level: level, tiles: tiles), isNull);
      }
    });
  });

  group('LevelParser', () {
    test('convierte un blueprint válido en piezas de dominio', () {
      final level = LevelParser.parse(_validBlueprint());
      expect(level.id, 900);
      expect(level.title, 'Prueba');
      expect(level.width, 2);
      expect(level.height, 2);
      expect(level.parMoves, 1);
      expect(
        level.initialAt(0, 0),
        const Tile(type: TileType.source, rotation: 1),
      );
      expect(
        level.initialAt(0, 1),
        const Tile(type: TileType.elbow, rotation: 1),
      );
      expect(level.initialAt(1, 0), Tile.empty);
      expect(
        level.solutionAt(0, 1),
        const Tile(type: TileType.elbow, rotation: 2),
      );
    });

    test('rechaza un par que no coincide con la solución', () {
      const blueprint = LevelBlueprint(
        id: 901,
        chapter: 0,
        title: 'Par incorrecto',
        width: 2,
        height: 2,
        parMoves: 2,
        initial: <String>['S1 L1', '. B0'],
        solution: <String>['S1 L2', '. B0'],
      );
      expect(
        () => LevelParser.parse(blueprint),
        throwsA(isA<FormatException>()),
      );
    });

    test('rechaza piezas con formato desconocido', () {
      const blueprint = LevelBlueprint(
        id: 902,
        chapter: 0,
        title: 'Pieza rara',
        width: 2,
        height: 1,
        parMoves: 0,
        initial: <String>['S1 X9'],
        solution: <String>['S1 X9'],
      );
      expect(
        () => LevelParser.parse(blueprint),
        throwsA(isA<FormatException>()),
      );
    });

    test('rechaza filas con un número incorrecto de piezas', () {
      const blueprint = LevelBlueprint(
        id: 903,
        chapter: 0,
        title: 'Fila corta',
        width: 2,
        height: 1,
        parMoves: 0,
        initial: <String>['S1 L0 B0'],
        solution: <String>['S1 L0 B0'],
      );
      expect(
        () => LevelParser.parse(blueprint),
        throwsA(isA<FormatException>()),
      );
    });

    test('rechaza una fuente o farol que cambia de orientación', () {
      const blueprint = LevelBlueprint(
        id: 904,
        chapter: 0,
        title: 'Farol movido',
        width: 2,
        height: 2,
        parMoves: 1,
        initial: <String>['S1 L1', '. B0'],
        solution: <String>['S1 L2', '. B1'],
      );
      expect(
        () => LevelParser.parse(blueprint),
        throwsA(isA<FormatException>()),
      );
    });

    test('rechaza una solución de referencia que no enciende los faroles', () {
      const blueprint = LevelBlueprint(
        id: 905,
        chapter: 0,
        title: 'Solución apagada',
        width: 2,
        height: 2,
        parMoves: 0,
        initial: <String>['S1 L2', '. B0'],
        solution: <String>['S1 L2', '. B0'],
      );
      // La solución sí es válida aquí, pero el tablero inicial ya está
      // resuelto, así que debe rechazarse.
      expect(
        () => LevelParser.parse(blueprint),
        throwsA(isA<FormatException>()),
      );
    });

    test('rechaza un nivel sin faroles', () {
      const blueprint = LevelBlueprint(
        id: 906,
        chapter: 0,
        title: 'Sin faroles',
        width: 2,
        height: 1,
        parMoves: 1,
        initial: <String>['S1 L0'],
        solution: <String>['S1 L1'],
      );
      expect(
        () => LevelParser.parse(blueprint),
        throwsA(isA<FormatException>()),
      );
    });
  });
}
