/// Piezas y orientaciones del tablero de «Corazón de Luz».
///
/// Este archivo es Dart puro: no conoce Flutter ni la persistencia.
library;

/// Direcciones en sentido horario. El orden importa: rotar una pieza en
/// sentido horario equivale a sumar 1 al índice de cada dirección.
enum Direction {
  north,
  east,
  south,
  west;

  Direction get opposite => Direction.values[(index + 2) % 4];

  int get deltaRow => switch (this) {
    Direction.north => -1,
    Direction.east => 0,
    Direction.south => 1,
    Direction.west => 0,
  };

  int get deltaColumn => switch (this) {
    Direction.north => 0,
    Direction.east => 1,
    Direction.south => 0,
    Direction.west => -1,
  };
}

/// Máscaras de bits para los puertos de una pieza.
abstract final class Ports {
  static const int north = 1 << 0;
  static const int east = 1 << 1;
  static const int south = 1 << 2;
  static const int west = 1 << 3;
}

enum TileType {
  empty,
  source,
  bulb,
  straight,
  elbow,
  tee;

  bool get isConduit =>
      this == TileType.straight ||
      this == TileType.elbow ||
      this == TileType.tee;

  bool get isSource => this == TileType.source;
  bool get isBulb => this == TileType.bulb;
  bool get isEmpty => this == TileType.empty;
}

/// Gira una máscara de puertos [steps] cuartos de vuelta en sentido horario.
int rotatePorts(int mask, int steps) {
  final normalized = steps % 4;
  var result = 0;
  for (var direction = 0; direction < 4; direction++) {
    if (mask & (1 << direction) != 0) {
      result |= 1 << ((direction + normalized) % 4);
    }
  }
  return result;
}

/// Una pieza sobre una celda.
///
/// [rotation] son cuartos de vuelta en sentido horario respecto a la
/// orientación canónica del tipo:
///  * fuente y farol: puerto al norte;
///  * recto: norte-sur;
///  * codo: norte-este;
///  * tee: norte-este-sur.
class Tile {
  const Tile({required this.type, this.rotation = 0})
    : assert(rotation >= 0 && rotation < 4, 'rotation debe estar entre 0 y 3');

  static const Tile empty = Tile(type: TileType.empty);

  final TileType type;
  final int rotation;

  bool get isEmpty => type.isEmpty;
  bool get isSource => type.isSource;
  bool get isBulb => type.isBulb;

  /// Solo los conductos pueden girar. La fuente y los faroles son anclas.
  bool get isRotatable => type.isConduit;

  int get _canonicalPorts => switch (type) {
    TileType.empty => 0,
    TileType.source || TileType.bulb => Ports.north,
    TileType.straight => Ports.north | Ports.south,
    TileType.elbow => Ports.north | Ports.east,
    TileType.tee => Ports.north | Ports.east | Ports.south,
  };

  /// Máscara de puertos en la orientación actual.
  int get ports => rotatePorts(_canonicalPorts, rotation);

  bool hasPort(Direction direction) => ports & (1 << direction.index) != 0;

  /// Devuelve la pieza girada [steps] cuartos de vuelta en sentido horario.
  Tile rotated([int steps = 1]) =>
      Tile(type: type, rotation: (rotation + steps) % 4);

  @override
  bool operator ==(Object other) =>
      other is Tile && other.type == type && other.rotation == rotation;

  @override
  int get hashCode => Object.hash(type, rotation);

  @override
  String toString() => 'Tile($type, rot: $rotation)';
}
