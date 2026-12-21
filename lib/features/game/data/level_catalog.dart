import '../domain/entities/level.dart';
import '../domain/entities/tile.dart';
import '../domain/services/light_network.dart';
import 'level_blueprints.dart';

/// Información editorial de un capítulo de la campaña.
class LevelChapter {
  const LevelChapter({
    required this.index,
    required this.kicker,
    required this.title,
    required this.description,
    required this.levels,
  });

  final int index;
  final String kicker;
  final String title;
  final String description;
  final List<Level> levels;

  int get totalStars => levels.length * 3;
}

/// Catálogo inmutable de niveles, construido una sola vez a partir de los
/// datos declarativos de [levelBlueprints].
abstract final class LevelCatalog {
  static final List<Level> levels = List.unmodifiable(
    levelBlueprints.map(LevelParser.parse),
  );

  static final List<LevelChapter> chapters = List.unmodifiable(
    _buildChapters(),
  );

  static int get levelCount => levels.length;
  static int get totalStars => levels.length * 3;

  static Level? tryById(int id) {
    for (final level in levels) {
      if (level.id == id) return level;
    }
    return null;
  }

  static Level byId(int id) {
    final level = tryById(id);
    if (level == null) {
      throw ArgumentError.value(id, 'id', 'No existe un nivel con ese id');
    }
    return level;
  }

  static int indexOf(int id) => levels.indexWhere((level) => level.id == id);

  static Level? nextOf(int id) {
    final index = indexOf(id);
    if (index < 0 || index + 1 >= levels.length) return null;
    return levels[index + 1];
  }

  static Level? previousOf(int id) {
    final index = indexOf(id);
    if (index <= 0) return null;
    return levels[index - 1];
  }

  static List<LevelChapter> _buildChapters() {
    const editorial = <({String kicker, String title, String description})>[
      (
        kicker: 'Capítulo I',
        title: 'Amanecer en el Valle',
        description:
            'Los primeros rayos besan la cordillera y despiertan los faroles.',
      ),
      (
        kicker: 'Capítulo II',
        title: 'El río de las luces',
        description: 'El Tuluá cruza la ciudad y reparte luz entre puentes, palmas y balcones.',
      ),
      (
        kicker: 'Capítulo III',
        title: 'Feria y memoria',
        description: 'Plaza, mecato y guadua: la ciudad se viste de fiesta y comparte su luz.',
      ),
      (
        kicker: 'Capítulo IV',
        title: 'Corazón del Valle',
        description: 'La luz vuelve a casa: Tuluá late en el centro del Valle y enciende su corazón.',
      ),
    ];

    return [
      for (
        var chapterIndex = 0;
        chapterIndex < editorial.length;
        chapterIndex++
      )
        LevelChapter(
          index: chapterIndex,
          kicker: editorial[chapterIndex].kicker,
          title: editorial[chapterIndex].title,
          description: editorial[chapterIndex].description,
          levels: List.unmodifiable(
            levels.where((level) => level.chapter == chapterIndex),
          ),
        ),
    ];
  }
}

/// Convierte las filas de texto de un [LevelBlueprint] en piezas de dominio.
abstract final class LevelParser {
  static final RegExp _tokenPattern = RegExp(r'^([SBILT])([0-3])$');

  static final RegExp _whitespace = RegExp(r'\s+');

  static Level parse(LevelBlueprint blueprint) {
    final initial = _parseGrid(blueprint, blueprint.initial, 'initial');
    final solution = _parseGrid(blueprint, blueprint.solution, 'solution');

    var sources = 0;
    var bulbs = 0;
    var rotatable = 0;
    var computedPar = 0;

    for (var index = 0; index < initial.length; index++) {
      final start = initial[index];
      final target = solution[index];
      if (start.type != target.type) {
        throw FormatException(
          'Nivel ${blueprint.id}: la pieza $index cambia de tipo entre '
          'el estado inicial y la solución.',
        );
      }
      if (!start.isRotatable && start.rotation != target.rotation) {
        throw FormatException(
          'Nivel ${blueprint.id}: el sol o el farol $index no pueden girar.',
        );
      }
      if (start.isSource) sources++;
      if (start.isBulb) bulbs++;
      if (start.isRotatable) {
        rotatable++;
        computedPar += (target.rotation - start.rotation) % 4;
      }
    }

    if (sources == 0) {
      throw FormatException('Nivel ${blueprint.id}: falta un sol que dé luz.');
    }
    if (bulbs == 0) {
      throw FormatException('Nivel ${blueprint.id}: falta al menos un farol.');
    }
    if (rotatable == 0) {
      throw FormatException(
        'Nivel ${blueprint.id}: no hay piezas que se puedan girar.',
      );
    }
    if (computedPar != blueprint.parMoves) {
      throw FormatException(
        'Nivel ${blueprint.id}: parMoves=${blueprint.parMoves} no coincide con '
        'la solución de referencia ($computedPar giros).',
      );
    }

    // Validación real (no solo assert): si un nivel llegase mal editado,
    // queremos detectarlo al construir el catálogo y no en mitad de una partida.
    final solved = LightNetwork.isSolved(
      width: blueprint.width,
      height: blueprint.height,
      tiles: solution,
    );
    if (!solved) {
      throw FormatException(
        'Nivel ${blueprint.id}: la solución de referencia no enciende todos '
        'los faroles.',
      );
    }
    final initiallySolved = LightNetwork.isSolved(
      width: blueprint.width,
      height: blueprint.height,
      tiles: initial,
    );
    if (initiallySolved) {
      throw FormatException(
        'Nivel ${blueprint.id}: el tablero inicial ya está resuelto.',
      );
    }

    return Level(
      id: blueprint.id,
      chapter: blueprint.chapter,
      title: blueprint.title,
      width: blueprint.width,
      height: blueprint.height,
      parMoves: blueprint.parMoves,
      initialTiles: List.unmodifiable(initial),
      solutionTiles: List.unmodifiable(solution),
    );
  }

  static List<Tile> _parseGrid(
    LevelBlueprint blueprint,
    List<String> rows,
    String label,
  ) {
    if (rows.length != blueprint.height) {
      throw FormatException(
        'Nivel ${blueprint.id}: `$label` debe tener ${blueprint.height} filas.',
      );
    }

    final tiles = <Tile>[];
    for (var row = 0; row < rows.length; row++) {
      final tokens = rows[row]
          .trim()
          .split(_whitespace)
          .where((token) => token.isNotEmpty)
          .toList(growable: false);
      if (tokens.length != blueprint.width) {
        throw FormatException(
          'Nivel ${blueprint.id}: la fila $row de `$label` tiene '
          '${tokens.length} piezas y se esperaban ${blueprint.width}.',
        );
      }
      for (final token in tokens) {
        tiles.add(_parseTile(blueprint.id, token));
      }
    }
    return tiles;
  }

  static Tile _parseTile(int levelId, String token) {
    if (token == '.') return Tile.empty;
    final match = _tokenPattern.firstMatch(token);
    if (match == null) {
      throw FormatException(
        'Nivel $levelId: pieza inválida "$token" (usa ., S0, B2, I1, L3, T0…).',
      );
    }
    final type = switch (match.group(1)) {
      'S' => TileType.source,
      'B' => TileType.bulb,
      'I' => TileType.straight,
      'L' => TileType.elbow,
      'T' => TileType.tee,
      _ => throw FormatException(
        'Nivel $levelId: tipo desconocido en "$token".',
      ),
    };
    return Tile(type: type, rotation: int.parse(match.group(2)!));
  }
}
