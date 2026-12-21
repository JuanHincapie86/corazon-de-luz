import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:corazon_de_luz/features/game/data/game_data_codec.dart';
import 'package:corazon_de_luz/features/game/domain/entities/game_snapshot.dart';
import 'package:corazon_de_luz/features/game/domain/entities/level_progress.dart';

void main() {
  group('GameDataCodec · progreso', () {
    test('serializa y recupera el progreso sin pérdidas', () {
      final completedAt = DateTime.utc(2026, 2, 14, 21, 30);
      final progress = CampaignProgress(
        levels: <int, LevelProgress>{
          1: LevelProgress(
            levelId: 1,
            stars: 3,
            bestMoves: 3,
            bestTimeSeconds: 24,
            completedAt: completedAt,
          ),
          7: LevelProgress(
            levelId: 7,
            stars: 2,
            bestMoves: 19,
            bestTimeSeconds: 185,
            completedAt: completedAt.add(const Duration(days: 2)),
          ),
        },
      );

      final decoded = GameDataCodec.decodeProgress(
        GameDataCodec.encodeProgress(progress),
      );

      expect(decoded.levels.keys, unorderedEquals(<int>[1, 7]));
      final first = decoded.forLevel(1)!;
      expect(first.stars, 3);
      expect(first.bestMoves, 3);
      expect(first.bestTimeSeconds, 24);
      expect(first.completedAt, completedAt);
      expect(decoded.forLevel(7)!.bestTimeSeconds, 185);
      expect(decoded.totalStars, 5);
    });

    test('datos vacíos, corruptos o de otro tipo devuelven campaña vacía', () {
      expect(GameDataCodec.decodeProgress(null).levels, isEmpty);
      expect(GameDataCodec.decodeProgress('').levels, isEmpty);
      expect(GameDataCodec.decodeProgress('no es json').levels, isEmpty);
      expect(GameDataCodec.decodeProgress('[1,2,3]').levels, isEmpty);
      expect(
        GameDataCodec.decodeProgress('{"version":1,"levels":"mal"}').levels,
        isEmpty,
      );
    });

    test('ignora entradas inválidas pero conserva las válidas', () {
      final raw = jsonEncode(<String, dynamic>{
        'version': 1,
        'levels': <String, dynamic>{
          '1': <String, dynamic>{
            'stars': 3,
            'bestMoves': 4,
            'bestTimeSeconds': 30,
            'completedAt': '2026-01-01T00:00:00.000Z',
          },
          '2': <String, dynamic>{
            'stars': 9,
            'bestMoves': 4,
            'bestTimeSeconds': 30,
          },
          'x': <String, dynamic>{
            'stars': 2,
            'bestMoves': 4,
            'bestTimeSeconds': 30,
          },
          '3': 'no es un mapa',
        },
      });
      final decoded = GameDataCodec.decodeProgress(raw);
      expect(decoded.levels.keys, <int>[1]);
      expect(decoded.totalStars, 3);
    });
  });

  group('GameDataCodec · partida en curso', () {
    test('serializa y recupera un snapshot', () {
      const snapshot = GameSnapshot(
        levelId: 4,
        rotations: <int>[1, 0, 3, 2],
        moves: 6,
        hintsUsed: 1,
        elapsedSeconds: 73,
      );
      final decoded = GameDataCodec.decodeSnapshot(
        GameDataCodec.encodeSnapshot(snapshot),
      );
      expect(decoded, isNotNull);
      expect(decoded!.levelId, 4);
      expect(decoded.rotations, <int>[1, 0, 3, 2]);
      expect(decoded.moves, 6);
      expect(decoded.hintsUsed, 1);
      expect(decoded.elapsedSeconds, 73);
    });

    test('rechaza snapshots corruptos o con rotaciones fuera de rango', () {
      expect(GameDataCodec.decodeSnapshot(null), isNull);
      expect(GameDataCodec.decodeSnapshot('{'), isNull);
      expect(
        GameDataCodec.decodeSnapshot(
          '{"levelId":1,"rotations":[0,4],"moves":1,"hintsUsed":0,"elapsedSeconds":5}',
        ),
        isNull,
      );
      expect(
        GameDataCodec.decodeSnapshot(
          '{"levelId":1,"rotations":[0,"x"],"moves":1,"hintsUsed":0,"elapsedSeconds":5}',
        ),
        isNull,
      );
      expect(
        GameDataCodec.decodeSnapshot(
          '{"levelId":1,"rotations":[0],"moves":-2,"hintsUsed":0,"elapsedSeconds":5}',
        ),
        isNull,
      );
      expect(
        GameDataCodec.decodeSnapshot(
          '{"levelId":1,"moves":1,"hintsUsed":0,"elapsedSeconds":5}',
        ),
        isNull,
      );
    });
  });
}
