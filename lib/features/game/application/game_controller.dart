import 'dart:async';

import 'package:flutter/foundation.dart';

import '../domain/entities/game_snapshot.dart';
import '../domain/entities/level.dart';
import '../domain/entities/level_result.dart';
import '../domain/entities/tile.dart';
import '../domain/repositories/game_repository.dart';
import '../domain/services/hint_finder.dart';
import '../domain/services/light_network.dart';
import '../domain/services/star_rating.dart';

enum GameStatus { loading, playing, solved }

class _MoveRecord {
  const _MoveRecord({
    required this.index,
    required this.rotation,
    required this.turns,
    required this.moves,
    required this.hintsUsed,
  });

  final int index;
  final int rotation;
  final int turns;
  final int moves;
  final int hintsUsed;
}

/// Orquesta una partida: reglas, historial, pistas, cronómetro y guardado.
///
/// No conoce widgets ni SharedPreferences; solo el contrato [GameRepository].
class GameController extends ChangeNotifier {
  GameController({
    required this.level,
    required this.repository,
    this.onSolved,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now {
    _tiles = List.unmodifiable(level.initialTiles);
    _turns = [for (final tile in level.initialTiles) tile.rotation];
    _flow = LightNetwork.propagate(
      width: level.width,
      height: level.height,
      tiles: _tiles,
    );
  }

  final Level level;
  final GameRepository repository;
  final DateTime Function() _clock;

  /// Se invoca una sola vez por partida resuelta.
  final ValueChanged<LevelResult>? onSolved;

  late List<Tile> _tiles;
  late List<int> _turns;
  LightFlow _flow = LightFlow.empty;
  final List<_MoveRecord> _history = [];

  GameStatus _status = GameStatus.loading;
  int _moves = 0;
  int _hintsUsed = 0;
  int _elapsedSeconds = 0;
  int _ticksSinceSnapshot = 0;
  int _hintTileIndex = -1;
  int _hintSequence = 0;
  int _boardEpoch = 0;
  bool _paused = false;
  bool _disposed = false;
  LevelResult? _lastResult;
  Future<void> _writeQueue = Future<void>.value();
  final ValueNotifier<int> _elapsedNotifier = ValueNotifier<int>(0);

  // ── Lectura de estado ────────────────────────────────────────────────
  GameStatus get status => _status;
  bool get isReady => _status != GameStatus.loading;
  bool get isSolved => _status == GameStatus.solved;
  bool get isPaused => _paused;

  List<Tile> get tiles => _tiles;

  /// Vueltas acumuladas de cada pieza para animar la rotación sin saltos.
  List<int> get turns => List.unmodifiable(_turns);

  LightFlow get flow => _flow;
  int get moves => _moves;
  int get hintsUsed => _hintsUsed;
  int get elapsedSeconds => _elapsedSeconds;
  int get hintsRemaining =>
      (level.hintLimit - _hintsUsed).clamp(0, level.hintLimit);
  int get parMoves => level.parMoves;
  int get boardEpoch => _boardEpoch;
  int? get hintedTileIndex => _hintTileIndex < 0 ? null : _hintTileIndex;
  int get hintSequence => _hintSequence;
  LevelResult? get lastResult => _lastResult;

  ValueListenable<int> get elapsedListenable => _elapsedNotifier;

  bool get canUndo => _status == GameStatus.playing && _history.isNotEmpty;

  bool get canRequestHint =>
      _status == GameStatus.playing && hintsRemaining > 0;

  bool isRotatableAt(int index) =>
      index >= 0 && index < _tiles.length && _tiles[index].isRotatable;

  bool canRotateAt(int index) =>
      _status == GameStatus.playing && isRotatableAt(index);

  // ── Ciclo de vida ────────────────────────────────────────────────────

  /// Carga una partida en curso si existe y es válida; si no, empieza limpia.
  Future<void> initialize() async {
    if (_status != GameStatus.loading) return;

    GameSnapshot? snapshot;
    try {
      snapshot = await repository.loadSnapshot(level.id);
    } catch (_) {
      snapshot = null;
    }
    if (_disposed) return;

    if (snapshot != null && _isValidSnapshot(snapshot)) {
      _restoreFromSnapshot(snapshot);
    } else {
      _resetToInitial();
    }
    _status = GameStatus.playing;
    _paused = false;
    _recomputeFlow();
    _safeNotify();
  }

  /// Avanza un segundo. La pantalla es quien posee el temporizador.
  void tickSecond() {
    if (_status != GameStatus.playing || _paused) return;
    _elapsedSeconds++;
    _elapsedNotifier.value = _elapsedSeconds;
    _ticksSinceSnapshot++;
    if (_ticksSinceSnapshot >= 10) {
      _ticksSinceSnapshot = 0;
      _persistSnapshot();
    }
  }

  void pause() {
    if (_paused) return;
    _paused = true;
    _persistSnapshot();
  }

  void resume() {
    _paused = false;
  }

  // ── Acciones del jugador ─────────────────────────────────────────────

  /// Gira la pieza [index] un cuarto de vuelta en sentido horario.
  bool rotateAt(int index) {
    if (!canRotateAt(index)) return false;
    _applyRotation(index, fromHint: false);
    return true;
  }

  bool undo() {
    if (!canUndo) return false;
    final record = _history.removeLast();
    final next = List<Tile>.of(_tiles);
    next[record.index] = Tile(
      type: next[record.index].type,
      rotation: record.rotation,
    );
    _tiles = List.unmodifiable(next);
    _turns[record.index] = record.turns;
    _moves = record.moves;
    _hintsUsed = record.hintsUsed;
    _hintTileIndex = -1;
    _recomputeFlow();
    _persistSnapshot();
    _safeNotify();
    return true;
  }

  /// Gira una pieza mal orientada hacia la solución de referencia.
  bool requestHint() {
    if (!canRequestHint) return false;
    final index = HintFinder.nextTileIndex(level: level, tiles: _tiles);
    if (index == null) return false;
    _applyRotation(index, fromHint: true);
    return true;
  }

  void clearHintHighlight() {
    if (_hintTileIndex == -1) return;
    _hintTileIndex = -1;
    _safeNotify();
  }

  /// Reinicia el intento actual sin tocar el progreso de la campaña.
  void restart() {
    if (_status == GameStatus.loading) return;
    _resetToInitial();
    _boardEpoch++;
    _hintSequence++;
    _status = GameStatus.playing;
    _paused = false;
    _lastResult = null;
    _recomputeFlow();
    _enqueue(() => repository.clearSnapshot(level.id));
    _safeNotify();
  }

  // ── Internos ─────────────────────────────────────────────────────────

  void _applyRotation(int index, {required bool fromHint}) {
    _history.add(
      _MoveRecord(
        index: index,
        rotation: _tiles[index].rotation,
        turns: _turns[index],
        moves: _moves,
        hintsUsed: _hintsUsed,
      ),
    );

    final next = List<Tile>.of(_tiles);
    next[index] = next[index].rotated();
    _tiles = List.unmodifiable(next);
    _turns[index] = _turns[index] + 1;
    _moves++;

    if (fromHint) {
      _hintsUsed++;
      _hintTileIndex = index;
      _hintSequence++;
    } else {
      _hintTileIndex = -1;
    }

    _recomputeFlow();
    if (_flow.isSolved) {
      _finishLevel();
    } else {
      _persistSnapshot();
    }
    _safeNotify();
  }

  void _finishLevel() {
    _status = GameStatus.solved;
    final result = LevelResult(
      levelId: level.id,
      stars: StarRating.calculate(
        moves: _moves,
        parMoves: level.parMoves,
        hintsUsed: _hintsUsed,
      ),
      moves: _moves,
      hintsUsed: _hintsUsed,
      elapsedSeconds: _elapsedSeconds,
      completedAt: _clock(),
    );
    _lastResult = result;
    _enqueue(() => repository.clearSnapshot(level.id));
    onSolved?.call(result);
  }

  void _recomputeFlow() {
    _flow = LightNetwork.propagate(
      width: level.width,
      height: level.height,
      tiles: _tiles,
    );
  }

  void _resetToInitial() {
    _tiles = List.unmodifiable(level.initialTiles);
    _turns
      ..clear()
      ..addAll([for (final tile in level.initialTiles) tile.rotation]);
    _history.clear();
    _moves = 0;
    _hintsUsed = 0;
    _elapsedSeconds = 0;
    _ticksSinceSnapshot = 0;
    _elapsedNotifier.value = 0;
    _hintTileIndex = -1;
  }

  bool _isValidSnapshot(GameSnapshot snapshot) {
    if (snapshot.levelId != level.id) return false;
    if (snapshot.rotations.length != level.cellCount) return false;
    if (snapshot.moves < 0 || snapshot.elapsedSeconds < 0) return false;
    if (snapshot.hintsUsed < 0 || snapshot.hintsUsed > level.hintLimit) {
      return false;
    }
    if (snapshot.hintsUsed > snapshot.moves) return false;

    final restored = <Tile>[];
    for (var index = 0; index < level.cellCount; index++) {
      final initial = level.initialTiles[index];
      final rotation = snapshot.rotations[index];
      if (rotation < 0 || rotation > 3) return false;
      if (!initial.isRotatable && rotation != initial.rotation) return false;
      restored.add(Tile(type: initial.type, rotation: rotation));
    }

    // Una partida ya resuelta no debe reabrirse como si siguiera en curso.
    return !LightNetwork.isSolved(
      width: level.width,
      height: level.height,
      tiles: restored,
    );
  }

  void _restoreFromSnapshot(GameSnapshot snapshot) {
    _tiles = List.unmodifiable([
      for (var index = 0; index < level.cellCount; index++)
        Tile(
          type: level.initialTiles[index].type,
          rotation: snapshot.rotations[index],
        ),
    ]);
    _turns
      ..clear()
      ..addAll(snapshot.rotations);
    _history.clear();
    _moves = snapshot.moves;
    _hintsUsed = snapshot.hintsUsed;
    _elapsedSeconds = snapshot.elapsedSeconds;
    _elapsedNotifier.value = _elapsedSeconds;
    _ticksSinceSnapshot = 0;
    _hintTileIndex = -1;
    _lastResult = null;
  }

  GameSnapshot _buildSnapshot() => GameSnapshot(
    levelId: level.id,
    rotations: List.unmodifiable([for (final tile in _tiles) tile.rotation]),
    moves: _moves,
    hintsUsed: _hintsUsed,
    elapsedSeconds: _elapsedSeconds,
  );

  void _persistSnapshot() {
    if (_status != GameStatus.playing || _disposed) return;
    if (_moves == 0) {
      _enqueue(() => repository.clearSnapshot(level.id));
      return;
    }
    final snapshot = _buildSnapshot();
    _enqueue(() => repository.saveSnapshot(snapshot));
  }

  void _enqueue(Future<void> Function() action) {
    _writeQueue = _writeQueue.then((_) => action()).catchError((Object _) {
      // Un fallo de disco no debe interrumpir la partida.
    });
  }

  /// Espera a que terminen los guardados pendientes (útil en tests y al salir).
  Future<void> settle() => _writeQueue;

  void _safeNotify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    if (_disposed) return;
    _persistSnapshot();
    _disposed = true;
    _elapsedNotifier.dispose();
    super.dispose();
  }
}
