import 'package:flutter_test/flutter_test.dart';
import 'package:corazon_de_luz/features/game/domain/entities/tile.dart';
import 'package:corazon_de_luz/features/game/domain/services/light_network.dart';

void main() {
  group('LightNetwork.propagate', () {
    test('fuente mirando al este enciende un farol que mira al oeste', () {
      final flow = LightNetwork.propagate(
        width: 2,
        height: 1,
        tiles: const <Tile>[
          Tile(type: TileType.source, rotation: 1), // puerto E
          Tile(type: TileType.bulb, rotation: 3), // puerto W
        ],
      );

      expect(flow.isSolved, isTrue);
      expect(flow.poweredTiles, <int>{0, 1});
      expect(flow.litBulbs, <int>{1});
      expect(flow.bulbCount, 1);
      expect(flow.sourceCount, 1);
      expect(flow.progress, 1);
    });

    test('no hay conexión si los puertos no se miran frente a frente', () {
      final flow = LightNetwork.propagate(
        width: 2,
        height: 1,
        tiles: const <Tile>[
          Tile(type: TileType.source, rotation: 1), // E
          Tile(type: TileType.bulb, rotation: 1), // E (no W)
        ],
      );

      expect(flow.isSolved, isFalse);
      expect(flow.poweredTiles, <int>{0});
      expect(flow.litBulbs, isEmpty);
    });

    test('la luz recorre un codo y un recto antes de llegar al farol', () {
      // Fila 0: S(0,0) → E, codo (0,1) W+S
      // Fila 1: vacío, recto (1,1) N+S
      // Fila 2: vacío, farol (2,1) N
      final flow = LightNetwork.propagate(
        width: 2,
        height: 3,
        tiles: const <Tile>[
          Tile(type: TileType.source, rotation: 1),
          Tile(type: TileType.elbow, rotation: 2), // S+W
          Tile.empty,
          Tile(type: TileType.straight, rotation: 0),
          Tile.empty,
          Tile(type: TileType.bulb, rotation: 0),
        ],
      );

      expect(flow.isSolved, isTrue);
      expect(flow.poweredTiles, <int>{0, 1, 3, 5});
      expect(flow.litBulbs, <int>{5});
    });

    test('un puerto hacia fuera del tablero no conecta con nada', () {
      final flow = LightNetwork.propagate(
        width: 1,
        height: 1,
        tiles: const <Tile>[Tile(type: TileType.source, rotation: 0)],
      );

      expect(flow.poweredTiles, <int>{0});
      expect(flow.isSolved, isFalse);
    });

    test('varias fuentes alimentan faroles independientes', () {
      // Dos filas independientes: fuente → farol en cada una.
      final flow = LightNetwork.propagate(
        width: 2,
        height: 2,
        tiles: const <Tile>[
          Tile(type: TileType.source, rotation: 1),
          Tile(type: TileType.bulb, rotation: 3),
          Tile(type: TileType.source, rotation: 1),
          Tile(type: TileType.bulb, rotation: 3),
        ],
      );

      expect(flow.isSolved, isTrue);
      expect(flow.sourceCount, 2);
      expect(flow.litBulbs, <int>{1, 3});
    });

    test('una rama en T puede alimentar dos faroles', () {
      // T en (1,1) con puertos N,E,W; fuentes/faroles alrededor.
      final flow = LightNetwork.propagate(
        width: 3,
        height: 3,
        tiles: const <Tile>[
          Tile.empty,
          Tile(type: TileType.bulb, rotation: 2), // (0,1) mira al sur
          Tile.empty,
          Tile(type: TileType.source, rotation: 1), // (1,0) mira al este
          Tile(type: TileType.tee, rotation: 3), // W+N+E
          Tile(type: TileType.bulb, rotation: 3), // (1,2) mira al oeste
          Tile.empty,
          Tile.empty,
          Tile.empty,
        ],
      );

      expect(flow.isSolved, isTrue);
      expect(flow.litBulbs, <int>{1, 5});
    });

    test('un tablero sin faroles nunca se considera resuelto', () {
      final flow = LightNetwork.propagate(
        width: 1,
        height: 1,
        tiles: const <Tile>[Tile(type: TileType.source)],
      );
      expect(flow.isSolved, isFalse);
      expect(flow.progress, 0);
    });
  });
}
