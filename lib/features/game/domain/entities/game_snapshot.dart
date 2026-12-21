/// Estado de una partida en curso para poder retomarla más tarde.
class GameSnapshot {
  const GameSnapshot({
    required this.levelId,
    required this.rotations,
    required this.moves,
    required this.hintsUsed,
    required this.elapsedSeconds,
  });

  final int levelId;
  final List<int> rotations;
  final int moves;
  final int hintsUsed;
  final int elapsedSeconds;
}
