import 'dart:convert';

import '../domain/entities/game_snapshot.dart';
import '../domain/entities/level_progress.dart';

/// Serialización tolerante a datos corruptos o de versiones anteriores.
abstract final class GameDataCodec {
  static String encodeProgress(CampaignProgress progress) {
    return jsonEncode({
      'version': 1,
      'levels': {
        for (final entry in progress.levels.entries)
          '${entry.key}': {
            'stars': entry.value.stars,
            'bestMoves': entry.value.bestMoves,
            'bestTimeSeconds': entry.value.bestTimeSeconds,
            'completedAt': entry.value.completedAt.toIso8601String(),
          },
      },
    });
  }

  static CampaignProgress decodeProgress(String? source) {
    if (source == null || source.isEmpty) return CampaignProgress.empty;
    try {
      final decoded = jsonDecode(source);
      if (decoded is! Map<String, dynamic>) return CampaignProgress.empty;
      final rawLevels = decoded['levels'];
      if (rawLevels is! Map<String, dynamic>) return CampaignProgress.empty;

      final levels = <int, LevelProgress>{};
      for (final entry in rawLevels.entries) {
        final levelId = int.tryParse(entry.key);
        final raw = entry.value;
        if (levelId == null || raw is! Map<String, dynamic>) continue;
        final stars = _asInt(raw['stars']);
        final bestMoves = _asInt(raw['bestMoves']);
        final bestTime = _asInt(raw['bestTimeSeconds']);
        final completedAt = DateTime.tryParse('${raw['completedAt']}');
        if (stars == null || bestMoves == null || bestTime == null) continue;
        if (stars < 1 || stars > 3 || bestMoves < 0 || bestTime < 0) continue;
        levels[levelId] = LevelProgress(
          levelId: levelId,
          stars: stars,
          bestMoves: bestMoves,
          bestTimeSeconds: bestTime,
          completedAt: completedAt ?? DateTime.fromMillisecondsSinceEpoch(0),
        );
      }
      return CampaignProgress(levels: Map.unmodifiable(levels));
    } on FormatException {
      return CampaignProgress.empty;
    }
  }

  static String encodeSnapshot(GameSnapshot snapshot) {
    return jsonEncode({
      'version': 1,
      'levelId': snapshot.levelId,
      'rotations': snapshot.rotations,
      'moves': snapshot.moves,
      'hintsUsed': snapshot.hintsUsed,
      'elapsedSeconds': snapshot.elapsedSeconds,
    });
  }

  static GameSnapshot? decodeSnapshot(String? source) {
    if (source == null || source.isEmpty) return null;
    try {
      final decoded = jsonDecode(source);
      if (decoded is! Map<String, dynamic>) return null;
      final levelId = _asInt(decoded['levelId']);
      final moves = _asInt(decoded['moves']);
      final hintsUsed = _asInt(decoded['hintsUsed']);
      final elapsedSeconds = _asInt(decoded['elapsedSeconds']);
      final rawRotations = decoded['rotations'];
      if (levelId == null ||
          moves == null ||
          hintsUsed == null ||
          elapsedSeconds == null ||
          rawRotations is! List ||
          moves < 0 ||
          hintsUsed < 0 ||
          elapsedSeconds < 0) {
        return null;
      }
      final rotations = <int>[];
      for (final value in rawRotations) {
        if (value is! int || value < 0 || value > 3) return null;
        rotations.add(value);
      }
      return GameSnapshot(
        levelId: levelId,
        rotations: List.unmodifiable(rotations),
        moves: moves,
        hintsUsed: hintsUsed,
        elapsedSeconds: elapsedSeconds,
      );
    } on FormatException {
      return null;
    }
  }

  static int? _asInt(Object? value) {
    if (value is int) return value;
    if (value is num && value == value.roundToDouble()) return value.toInt();
    return null;
  }
}
