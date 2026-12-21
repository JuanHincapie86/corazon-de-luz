#!/usr/bin/env python3
"""Envuelve la salida de generate_levels.py en el archivo Dart definitivo."""
from pathlib import Path

HEADER = '''/// Datos de los 24 rincones de «Corazón de Luz».
///
/// Cada fila es una lista de piezas separadas por espacios:
///   `.` vacío · `S` sol · `B` farol · `I` recto · `L` codo · `T` tee
/// El número indica cuartos de vuelta en sentido horario respecto a la
/// orientación canónica. `tool/generate_levels.py` produce estos tableros a
/// partir de árboles de luz y comprueba que la solución de referencia sea
/// válida. No edites las filas a mano sin regenerar y validar los niveles.
library;

class LevelBlueprint {
  const LevelBlueprint({
    required this.id,
    required this.chapter,
    required this.title,
    required this.width,
    required this.height,
    required this.parMoves,
    required this.initial,
    required this.solution,
  });

  final int id;
  final int chapter;
  final String title;
  final int width;
  final int height;
  final int parMoves;
  final List<String> initial;
  final List<String> solution;
}

const List<LevelBlueprint> levelBlueprints = [
'''


def main() -> None:
    body = Path("tool/levels_generated.txt").read_text(encoding="utf-8").rstrip()
    out = Path("lib/features/game/data/level_blueprints.dart")
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(HEADER + body + "\n];\n", encoding="utf-8")
    print("lib/features/game/data/level_blueprints.dart actualizado")


if __name__ == "__main__":
    main()
