/// Criterio único para calcular las estrellas de una partida.
abstract final class StarRating {
  static const int maxStars = 3;

  /// 3 estrellas: sin pistas y a lo sumo un giro por encima del par.
  /// 2 estrellas: hasta cuatro giros por encima del par.
  /// 1 estrella: el resto de partidas resueltas.
  static int calculate({
    required int moves,
    required int parMoves,
    required int hintsUsed,
  }) {
    if (hintsUsed == 0 && moves <= parMoves + 1) return 3;
    if (moves <= parMoves + 4) return 2;
    return 1;
  }
}
