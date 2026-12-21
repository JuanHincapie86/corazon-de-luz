import '../entities/level.dart';
import '../entities/tile.dart';

/// Sugiere la siguiente pieza a girar para acercarse a la solución de
/// referencia del nivel.
abstract final class HintFinder {
  /// Devuelve el índice de una pieza mal orientada, priorizando las que están
  /// a un solo giro de su orientación de referencia. Devuelve `null` si todas
  /// las piezas rotatorias ya coinciden.
  static int? nextTileIndex({required Level level, required List<Tile> tiles}) {
    var bestIndex = -1;
    var bestDistance = 5;

    for (var index = 0; index < tiles.length; index++) {
      final tile = tiles[index];
      if (!tile.isRotatable) continue;
      final reference = level.solutionTiles[index];
      final distance = (reference.rotation - tile.rotation) % 4;
      if (distance == 0) continue;
      if (distance < bestDistance) {
        bestDistance = distance;
        bestIndex = index;
        if (distance == 1) break;
      }
    }

    return bestIndex < 0 ? null : bestIndex;
  }
}
