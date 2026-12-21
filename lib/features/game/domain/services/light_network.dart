import '../entities/tile.dart';

/// Resultado de propagar la luz desde todas las fuentes del tablero.
class LightFlow {
  const LightFlow({
    required this.poweredTiles,
    required this.litBulbs,
    required this.bulbCount,
    required this.sourceCount,
  });

  static const LightFlow empty = LightFlow(
    poweredTiles: <int>{},
    litBulbs: <int>{},
    bulbCount: 0,
    sourceCount: 0,
  );

  /// Celdas alcanzadas por la luz, incluidas las fuentes.
  final Set<int> poweredTiles;

  /// Faroles que reciben luz.
  final Set<int> litBulbs;

  final int bulbCount;
  final int sourceCount;

  bool isPowered(int index) => poweredTiles.contains(index);
  bool isBulbLit(int index) => litBulbs.contains(index);

  bool get isSolved => bulbCount > 0 && litBulbs.length == bulbCount;

  double get progress {
    if (bulbCount == 0) return 0;
    return litBulbs.length / bulbCount;
  }
}

/// Reglas de conexión del juego. Un puerto solo conduce si la celda vecina
/// tiene el puerto opuesto mirando hacia él.
abstract final class LightNetwork {
  static LightFlow propagate({
    required int width,
    required int height,
    required List<Tile> tiles,
  }) {
    assert(
      tiles.length == width * height,
      'El tablero no coincide con su tamaño',
    );

    final sources = <int>[];
    var bulbCount = 0;
    for (var index = 0; index < tiles.length; index++) {
      final tile = tiles[index];
      if (tile.isSource) sources.add(index);
      if (tile.isBulb) bulbCount++;
    }

    final powered = <int>{...sources};
    final queue = <int>[...sources];
    var cursor = 0;

    while (cursor < queue.length) {
      final index = queue[cursor++];
      final tile = tiles[index];
      final row = index ~/ width;
      final column = index % width;

      for (final direction in Direction.values) {
        if (!tile.hasPort(direction)) continue;

        final nextRow = row + direction.deltaRow;
        final nextColumn = column + direction.deltaColumn;
        if (nextRow < 0 || nextRow >= height) continue;
        if (nextColumn < 0 || nextColumn >= width) continue;

        final neighbourIndex = nextRow * width + nextColumn;
        final neighbour = tiles[neighbourIndex];
        if (!neighbour.hasPort(direction.opposite)) continue;
        if (powered.add(neighbourIndex)) {
          queue.add(neighbourIndex);
        }
      }
    }

    final litBulbs = <int>{
      for (var index = 0; index < tiles.length; index++)
        if (tiles[index].isBulb && powered.contains(index)) index,
    };

    return LightFlow(
      poweredTiles: Set.unmodifiable(powered),
      litBulbs: Set.unmodifiable(litBulbs),
      bulbCount: bulbCount,
      sourceCount: sources.length,
    );
  }

  static bool isSolved({
    required int width,
    required int height,
    required List<Tile> tiles,
  }) => propagate(width: width, height: height, tiles: tiles).isSolved;
}
