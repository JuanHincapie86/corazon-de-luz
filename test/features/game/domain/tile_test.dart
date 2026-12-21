import 'package:flutter_test/flutter_test.dart';
import 'package:corazon_de_luz/features/game/domain/entities/tile.dart';

void main() {
  group('rotatePorts', () {
    test('gira cada puerto un cuarto de vuelta en sentido horario', () {
      expect(rotatePorts(Ports.north, 1), Ports.east);
      expect(rotatePorts(Ports.north, 2), Ports.south);
      expect(rotatePorts(Ports.east, 1), Ports.south);
      expect(
        rotatePorts(Ports.north | Ports.south, 1),
        Ports.east | Ports.west,
      );
      expect(
        rotatePorts(Ports.north | Ports.south, 2),
        Ports.north | Ports.south,
      );
    });

    test('da la vuelta completa y normaliza pasos negativos o grandes', () {
      expect(rotatePorts(Ports.west, 1), Ports.north);
      expect(rotatePorts(Ports.north, 4), Ports.north);
      expect(rotatePorts(Ports.north, 9), Ports.east);
      expect(rotatePorts(Ports.north, -3), Ports.east);
    });
  });

  group('Tile', () {
    test('cada tipo tiene los puertos canónicos esperados', () {
      expect(const Tile(type: TileType.empty).ports, 0);
      expect(const Tile(type: TileType.source).ports, Ports.north);
      expect(const Tile(type: TileType.bulb).ports, Ports.north);
      expect(
        const Tile(type: TileType.straight).ports,
        Ports.north | Ports.south,
      );
      expect(const Tile(type: TileType.elbow).ports, Ports.north | Ports.east);
      expect(
        const Tile(type: TileType.tee).ports,
        Ports.north | Ports.east | Ports.south,
      );
    });

    test(
      'rotated avanza en sentido horario y vuelve a la orientación inicial',
      () {
        const elbow = Tile(type: TileType.elbow);
        expect(elbow.rotated().ports, Ports.east | Ports.south);
        expect(elbow.rotated(2).ports, Ports.south | Ports.west);
        expect(elbow.rotated(3).ports, Ports.west | Ports.north);
        expect(elbow.rotated(4), elbow);
      },
    );

    test('solo los conductos son rotatorios', () {
      expect(const Tile(type: TileType.source).isRotatable, isFalse);
      expect(const Tile(type: TileType.bulb).isRotatable, isFalse);
      expect(const Tile(type: TileType.empty).isRotatable, isFalse);
      expect(const Tile(type: TileType.straight).isRotatable, isTrue);
      expect(const Tile(type: TileType.elbow).isRotatable, isTrue);
      expect(const Tile(type: TileType.tee).isRotatable, isTrue);
    });

    test('hasPort respeta la orientación actual', () {
      const source = Tile(type: TileType.source, rotation: 1);
      expect(source.hasPort(Direction.east), isTrue);
      expect(source.hasPort(Direction.north), isFalse);
      expect(Direction.east.opposite, Direction.west);
    });
  });
}
