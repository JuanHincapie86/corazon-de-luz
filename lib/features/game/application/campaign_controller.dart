import 'package:flutter/foundation.dart';

import '../domain/entities/level.dart';
import '../domain/entities/level_progress.dart';
import '../domain/entities/level_result.dart';
import '../domain/repositories/game_repository.dart';

/// Estado global de la campaña: progreso, desbloqueos y mejor puntuación.
class CampaignController extends ChangeNotifier {
  CampaignController({required this.repository, required List<Level> levels})
    : _levels = List.unmodifiable(levels);

  final GameRepository repository;
  final List<Level> _levels;

  CampaignProgress _progress = CampaignProgress.empty;
  bool _isLoading = true;
  bool _disposed = false;
  Object? _loadError;

  CampaignProgress get progress => _progress;
  bool get isLoading => _isLoading;
  Object? get loadError => _loadError;
  List<Level> get levels => _levels;

  int get totalLevels => _levels.length;
  int get completedCount => _progress.completedCount;
  int get totalStars => _progress.totalStars;
  int get totalPossibleStars => _levels.length * 3;
  bool get hasCompletedAll =>
      _levels.isNotEmpty && _levels.every((level) => isCompleted(level.id));

  Future<void> load() async {
    _isLoading = true;
    _loadError = null;
    _safeNotify();
    try {
      _progress = await repository.loadProgress();
    } catch (error) {
      _loadError = error;
      _progress = CampaignProgress.empty;
    } finally {
      _isLoading = false;
      _safeNotify();
    }
  }

  bool isCompleted(int levelId) => _progress.isCompleted(levelId);

  int starsFor(int levelId) => _progress.forLevel(levelId)?.stars ?? 0;

  LevelProgress? progressFor(int levelId) => _progress.forLevel(levelId);

  /// Un nivel se desbloquea al completar el anterior. El primero siempre está
  /// disponible.
  bool isUnlocked(int levelId) {
    final index = _levels.indexWhere((level) => level.id == levelId);
    if (index < 0) return false;
    if (index == 0) return true;
    return _progress.isCompleted(_levels[index - 1].id);
  }

  /// Siguiente nivel por completar, o `null` si la campaña ya está terminada.
  Level? get nextLevel {
    for (final level in _levels) {
      if (!isCompleted(level.id)) return level;
    }
    return null;
  }

  /// Nivel que debe abrir el botón «Continuar».
  Level? get continueLevel => nextLevel;

  /// Registra una partida resuelta, conservando siempre los mejores récords.
  Future<void> completeLevel(LevelResult result) async {
    final updated = _progress.withResult(result);
    _progress = updated;
    _safeNotify();
    try {
      await repository.saveProgress(updated);
    } catch (error) {
      _loadError = error;
      _safeNotify();
    }
  }

  /// Borra el progreso de la campaña y las partidas a medias.
  Future<void> resetProgress() async {
    _progress = CampaignProgress.empty;
    _safeNotify();
    try {
      await repository.saveProgress(_progress);
      await repository.clearAllSnapshots();
    } catch (error) {
      _loadError = error;
      _safeNotify();
    }
  }

  void _safeNotify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
