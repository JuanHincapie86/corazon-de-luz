import 'package:material_ui/material_ui.dart';

/// Paleta nocturna de Lumen: azules profundos, luz cian y acentos cálidos.
abstract final class LumenColors {
  static const Color night = Color(0xFF050817);
  static const Color deepIndigo = Color(0xFF0A0F2C);
  static const Color dusk = Color(0xFF171342);
  static const Color plum = Color(0xFF2A1650);

  static const Color surface = Color(0xFF111737);
  static const Color surfaceHigh = Color(0xFF1A2248);
  static const Color outline = Color(0xFF343D70);

  static const Color aqua = Color(0xFF6FE7F5);
  static const Color iris = Color(0xFFA493FF);
  static const Color rose = Color(0xFFFF9EC4);
  static const Color gold = Color(0xFFFFD28A);
  static const Color mint = Color(0xFF8BF2CE);
  static const Color coral = Color(0xFFFF8C8C);

  static const Color textPrimary = Color(0xFFF6F3FF);
  static const Color textSecondary = Color(0xFFB6BDE2);
  static const Color textMuted = Color(0xFF8189B6);

  static const Color ink = Color(0xFF071127);
}

/// Color identitario de cada capítulo y utilidades de contraste.
abstract final class LumenAccents {
  static const List<Color> chapters = <Color>[
    LumenColors.aqua,
    LumenColors.iris,
    LumenColors.rose,
    LumenColors.gold,
  ];

  static Color forChapter(int chapter) =>
      chapters[chapter.abs() % chapters.length];

  static Color lighten(Color color, [double amount = 0.6]) =>
      Color.lerp(color, Colors.white, amount)!;

  static Color darken(Color color, [double amount = 0.6]) =>
      Color.lerp(color, LumenColors.ink, amount)!;
}
