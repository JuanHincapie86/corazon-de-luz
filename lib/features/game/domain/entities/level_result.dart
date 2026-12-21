/// Resultado de una partida recién resuelta.
class LevelResult {
  const LevelResult({
    required this.levelId,
    required this.stars,
    required this.moves,
    required this.hintsUsed,
    required this.elapsedSeconds,
    required this.completedAt,
  }) : assert(stars >= 1 && stars <= 3),
       assert(moves >= 0),
       assert(hintsUsed >= 0),
       assert(elapsedSeconds >= 0);

  final int levelId;
  final int stars;
  final int moves;
  final int hintsUsed;
  final int elapsedSeconds;
  final DateTime completedAt;
}
