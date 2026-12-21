import 'level_result.dart';

/// Mejor resultado guardado para un nivel.
class LevelProgress {
  const LevelProgress({
    required this.levelId,
    required this.stars,
    required this.bestMoves,
    required this.bestTimeSeconds,
    required this.completedAt,
  }) : assert(stars >= 1 && stars <= 3),
       assert(bestMoves >= 0),
       assert(bestTimeSeconds >= 0);

  factory LevelProgress.fromResult(LevelResult result) => LevelProgress(
    levelId: result.levelId,
    stars: result.stars,
    bestMoves: result.moves,
    bestTimeSeconds: result.elapsedSeconds,
    completedAt: result.completedAt,
  );

  final int levelId;
  final int stars;
  final int bestMoves;
  final int bestTimeSeconds;
  final DateTime completedAt;

  /// Fusiona una nueva partida sin empeorar ningún récord.
  LevelProgress mergedWith(LevelResult result) {
    assert(result.levelId == levelId);
    return LevelProgress(
      levelId: levelId,
      stars: result.stars > stars ? result.stars : stars,
      bestMoves: result.moves < bestMoves ? result.moves : bestMoves,
      bestTimeSeconds: result.elapsedSeconds < bestTimeSeconds
          ? result.elapsedSeconds
          : bestTimeSeconds,
      completedAt: result.completedAt.isAfter(completedAt)
          ? result.completedAt
          : completedAt,
    );
  }
}

/// Progreso de toda la campaña. Solo contiene niveles completados.
class CampaignProgress {
  const CampaignProgress({this.levels = const <int, LevelProgress>{}});

  static const CampaignProgress empty = CampaignProgress();

  final Map<int, LevelProgress> levels;

  int get completedCount => levels.length;
  int get totalStars =>
      levels.values.fold(0, (total, progress) => total + progress.stars);

  LevelProgress? forLevel(int levelId) => levels[levelId];
  bool isCompleted(int levelId) => levels.containsKey(levelId);

  CampaignProgress withResult(LevelResult result) {
    final previous = levels[result.levelId];
    final next = previous == null
        ? LevelProgress.fromResult(result)
        : previous.mergedWith(result);
    return CampaignProgress(
      levels: Map.unmodifiable({...levels, result.levelId: next}),
    );
  }
}
