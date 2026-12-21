import 'package:shared_preferences/shared_preferences.dart';

import '../domain/entities/game_snapshot.dart';
import '../domain/entities/level_progress.dart';
import '../domain/repositories/game_repository.dart';
import 'game_data_codec.dart';

/// Persistencia local y ligera sobre SharedPreferences.
class SharedPreferencesGameRepository implements GameRepository {
  SharedPreferencesGameRepository(this._preferences);

  static const String progressKey = 'corazon.progress.v1';
  static const String snapshotPrefix = 'corazon.snapshot.v1.';

  static String snapshotKey(int levelId) => '$snapshotPrefix$levelId';

  final SharedPreferences _preferences;

  @override
  Future<CampaignProgress> loadProgress() async {
    return GameDataCodec.decodeProgress(_preferences.getString(progressKey));
  }

  @override
  Future<void> saveProgress(CampaignProgress progress) async {
    await _preferences.setString(
      progressKey,
      GameDataCodec.encodeProgress(progress),
    );
  }

  @override
  Future<GameSnapshot?> loadSnapshot(int levelId) async {
    return GameDataCodec.decodeSnapshot(
      _preferences.getString(snapshotKey(levelId)),
    );
  }

  @override
  Future<void> saveSnapshot(GameSnapshot snapshot) async {
    await _preferences.setString(
      snapshotKey(snapshot.levelId),
      GameDataCodec.encodeSnapshot(snapshot),
    );
  }

  @override
  Future<void> clearSnapshot(int levelId) async {
    await _preferences.remove(snapshotKey(levelId));
  }

  @override
  Future<void> clearAllSnapshots() async {
    final keys = _preferences
        .getKeys()
        .where((key) => key.startsWith(snapshotPrefix))
        .toList(growable: false);
    for (final key in keys) {
      await _preferences.remove(key);
    }
  }
}
