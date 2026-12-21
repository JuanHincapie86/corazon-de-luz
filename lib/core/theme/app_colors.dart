import 'package:material_ui/material_ui.dart';

/// Paleta de «Corazón de Luz», inspirada en Tuluá, Valle del Cauca.
///
/// Toma los tres colores de la bandera tulueña (rojo, verde y blanco) y los
/// combina con los tonos del valle al atardecer: papel, maíz, río y cacao.
abstract final class CorazonColors {
  // Papel y tinta.
  static const Color paper = Color(0xFFF8EACF);
  static const Color paperLight = Color(0xFFFFF8EA);
  static const Color paperDeep = Color(0xFFEDD8B3);
  static const Color ink = Color(0xFF2C1B15);
  static const Color inkSoft = Color(0xFF5C4336);
  static const Color inkMuted = Color(0xFF8D7260);

  // Bandera de Tuluá: rojo, verde y blanco.
  static const Color red = Color(0xFFC8403A);
  static const Color redDeep = Color(0xFF982B2B);
  static const Color green = Color(0xFF2E7D5B);
  static const Color greenDeep = Color(0xFF174B3A);
  static const Color greenLight = Color(0xFFB7D5B5);
  static const Color white = Color(0xFFFFFDF6);
  static const Color cream = Color(0xFFFFF4DF);

  // El valle: sol, río, atardecer y cacao.
  static const Color gold = Color(0xFFE2A23A);
  static const Color goldLight = Color(0xFFF5D48C);
  static const Color goldDeep = Color(0xFFAB711C);
  static const Color river = Color(0xFF2A93A3);
  static const Color riverLight = Color(0xFF8ED1D5);
  static const Color riverDeep = Color(0xFF1B6475);
  static const Color orange = Color(0xFFE8834A);
  static const Color coral = Color(0xFFD9534F);
  static const Color cocoa = Color(0xFF6B412E);

  // Tablero de baldosas esmaltadas.
  static const Color board = Color(0xFF173F34);
  static const Color boardDeep = Color(0xFF0B2720);
  static const Color boardLight = Color(0xFF285B4B);
}

/// Acento de cada capítulo: amanecer, río, feria y corazón.
abstract final class ValleAccents {
  static const List<Color> chapters = <Color>[
    CorazonColors.orange,
    CorazonColors.river,
    CorazonColors.gold,
    CorazonColors.red,
  ];

  static Color forChapter(int chapter) =>
      chapters[chapter.abs() % chapters.length];

  static Color lighten(Color color, [double amount = 0.6]) =>
      Color.lerp(color, Colors.white, amount)!;

  static Color darken(Color color, [double amount = 0.6]) =>
      Color.lerp(color, CorazonColors.ink, amount)!;

  /// Tono oscuro y legible del acento sobre papel crema.
  static Color inkFor(Color accent) =>
      Color.lerp(accent, CorazonColors.ink, 0.38)!;

  /// Tono suave del acento para fondos y bordes sobre papel.
  static Color washFor(Color accent, [double amount = 0.14]) =>
      Color.lerp(CorazonColors.paperLight, accent, amount)!;
}
