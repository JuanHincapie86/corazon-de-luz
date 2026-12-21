import 'tile.dart';

/// Un nivel autocontenido: tablero inicial, solución de referencia y par.
class Level {
  const Level({
    required this.id,
    required this.chapter,
    required this.title,
    required this.width,
    required this.height,
    required this.parMoves,
    required this.initialTiles,
    required this.solutionTiles,
    this.hintLimit = 3,
  }) : assert(width > 0 && height > 0),
       assert(initialTiles.length == width * height),
       assert(solutionTiles.length == width * height),
       assert(parMoves >= 0),
       assert(hintLimit > 0);

  /// Identificador estable (1..N) usado también como clave de persistencia.
  final int id;

  /// Índice de capítulo, empezando en 0.
  final int chapter;

  final String title;
  final int width;
  final int height;

  /// Movimientos de la solución de referencia. Sirve para las estrellas.
  final int parMoves;

  /// Pistas disponibles por intento.
  final int hintLimit;

  final List<Tile> initialTiles;
  final List<Tile> solutionTiles;

  int get cellCount => width * height;
  int get rotatableCount =>
      initialTiles.where((tile) => tile.isRotatable).length;
  int get bulbCount => initialTiles.where((tile) => tile.isBulb).length;
  int get sourceCount => initialTiles.where((tile) => tile.isSource).length;

  int indexOf(int row, int column) => row * width + column;

  bool contains(int row, int column) =>
      row >= 0 && row < height && column >= 0 && column < width;

  Tile initialAt(int row, int column) => initialTiles[indexOf(row, column)];
  Tile solutionAt(int row, int column) => solutionTiles[indexOf(row, column)];
}
