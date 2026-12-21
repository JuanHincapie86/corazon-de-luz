import 'package:corazon_de_luz/features/game/domain/entities/game_snapshot.dart';
import 'package:corazon_de_luz/features/game/domain/entities/level_progress.dart';
import 'package:corazon_de_luz/features/game/domain/repositories/game_repository.dart';
import 'package:corazon_de_luz/features/settings/domain/entities/app_settings.dart';
import 'package:corazon_de_luz/features/settings/domain/repositories/settings_repository.dart';

/// Repositorio en memoria que registra cada operación para poder inspeccionarla
/// en los tests sin tocar disco ni SharedPreferences.
class InMemoryGameRepository implements GameRepository {
  CampaignProgress progress = CampaignProgress.empty;
  final Map<int, GameSnapshot> snapshots = <int, GameSnapshot>{};
  final List<CampaignProgress> savedProgress = <CampaignProgress>[];
  final List<GameSnapshot> savedSnapshots = <GameSnapshot>[];
  final List<int> clearedSnapshots = <int>[];
  int clearAllSnapshotsCalls = 0;
  bool failProgressLoad = false;
  bool failProgressSave = false;

  @override
  Future<CampaignProgress> loadProgress() async {
    if (failProgressLoad) {
      throw StateError('Fallo de lectura simulado');
    }
    return progress;
  }

  @override
  Future<void> saveProgress(CampaignProgress progress) async {
    if (failProgressSave) {
      throw StateError('Fallo de escritura simulado');
    }
    this.progress = progress;
    savedProgress.add(progress);
  }

  @override
  Future<GameSnapshot?> loadSnapshot(int levelId) async => snapshots[levelId];

  @override
  Future<void> saveSnapshot(GameSnapshot snapshot) async {
    snapshots[snapshot.levelId] = snapshot;
    savedSnapshots.add(snapshot);
  }

  @override
  Future<void> clearSnapshot(int levelId) async {
    snapshots.remove(levelId);
    clearedSnapshots.add(levelId);
  }

  @override
  Future<void> clearAllSnapshots() async {
    snapshots.clear();
    clearAllSnapshotsCalls++;
  }
}

class InMemorySettingsRepository implements SettingsRepository {
  InMemorySettingsRepository({this.settings = const AppSettings()});

  AppSettings settings;
  int saveCalls = 0;
  bool failLoad = false;
  bool failSave = false;

  @override
  Future<AppSettings> load() async {
    if (failLoad) throw StateError('Fallo de lectura simulado');
    return settings;
  }

  @override
  Future<void> save(AppSettings settings) async {
    if (failSave) throw StateError('Fallo de escritura simulado');
    this.settings = settings;
    saveCalls++;
  }
}
