import 'package:flutter_test/flutter_test.dart';
import 'package:corazon_de_luz/features/game/domain/services/star_rating.dart';

void main() {
  group('StarRating.calculate', () {
    test('tres estrellas sin pistas y hasta un giro sobre el par', () {
      expect(StarRating.calculate(moves: 10, parMoves: 10, hintsUsed: 0), 3);
      expect(StarRating.calculate(moves: 11, parMoves: 10, hintsUsed: 0), 3);
    });

    test('usar una pista impide las tres estrellas', () {
      expect(StarRating.calculate(moves: 10, parMoves: 10, hintsUsed: 1), 2);
    });

    test('dos estrellas hasta cuatro giros sobre el par', () {
      expect(StarRating.calculate(moves: 14, parMoves: 10, hintsUsed: 0), 2);
      expect(StarRating.calculate(moves: 11, parMoves: 10, hintsUsed: 2), 2);
    });

    test('una estrella cuando la partida se aleja demasiado del par', () {
      expect(StarRating.calculate(moves: 15, parMoves: 10, hintsUsed: 0), 1);
      expect(StarRating.calculate(moves: 30, parMoves: 10, hintsUsed: 3), 1);
    });
  });
}
