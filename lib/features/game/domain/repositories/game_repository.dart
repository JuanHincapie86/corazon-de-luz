import '../entities/game_snapshot.dart';
import '../entities/level_progress.dart';

/// Contrato de persistencia del juego. La capa de dominio no sabe si los
/// datos viven en SharedPreferences, en memoria o en un servidor.
abstract interface class GameRepository {
  Future<CampaignProgress> loadProgress();

  Future<void> saveProgress(CampaignProgress progress);

  Future<GameSnapshot?> loadSnapshot(int levelId);

  Future<void> saveSnapshot(GameSnapshot snapshot);

  Future<void> clearSnapshot(int levelId);

  /// Elimina todas las partidas en curso (usado al reiniciar la campaña).
  Future<void> clearAllSnapshots();
}
