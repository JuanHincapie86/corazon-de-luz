import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Tipografía de «Corazón de Luz»: Caprasimo para los títulos (cálida, con
/// aire de cartel de feria) y Manrope para la interfaz.
abstract final class AppTypography {
  static const TextStyle displayLarge = TextStyle(
    fontFamily: 'Caprasimo',
    fontWeight: FontWeight.w400,
    fontSize: 58,
    height: 0.98,
    letterSpacing: -0.6,
    color: CorazonColors.ink,
  );

  static const TextStyle displayMedium = TextStyle(
    fontFamily: 'Caprasimo',
    fontWeight: FontWeight.w400,
    fontSize: 46,
    height: 1.0,
    letterSpacing: -0.4,
    color: CorazonColors.ink,
  );

  static const TextStyle displaySmall = TextStyle(
    fontFamily: 'Caprasimo',
    fontWeight: FontWeight.w400,
    fontSize: 36,
    height: 1.08,
    letterSpacing: -0.2,
    color: CorazonColors.ink,
  );

  static const TextStyle headlineLarge = TextStyle(
    fontFamily: 'Caprasimo',
    fontWeight: FontWeight.w400,
    fontSize: 29,
    height: 1.12,
    color: CorazonColors.ink,
  );

  static const TextStyle headlineMedium = TextStyle(
    fontFamily: 'Caprasimo',
    fontWeight: FontWeight.w400,
    fontSize: 25,
    height: 1.15,
    color: CorazonColors.ink,
  );

  static const TextStyle headlineSmall = TextStyle(
    fontFamily: 'Caprasimo',
    fontWeight: FontWeight.w400,
    fontSize: 22,
    height: 1.18,
    color: CorazonColors.ink,
  );

  static const TextStyle titleLarge = TextStyle(
    fontFamily: 'Manrope',
    fontWeight: FontWeight.w700,
    fontSize: 20,
    height: 1.25,
    color: CorazonColors.ink,
  );

  static const TextStyle titleMedium = TextStyle(
    fontFamily: 'Manrope',
    fontWeight: FontWeight.w700,
    fontSize: 16,
    height: 1.3,
    color: CorazonColors.ink,
  );

  static const TextStyle titleSmall = TextStyle(
    fontFamily: 'Manrope',
    fontWeight: FontWeight.w700,
    fontSize: 14,
    height: 1.3,
    color: CorazonColors.ink,
  );

  static const TextStyle bodyLarge = TextStyle(
    fontFamily: 'Manrope',
    fontWeight: FontWeight.w400,
    fontSize: 16,
    height: 1.55,
    color: CorazonColors.inkSoft,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontFamily: 'Manrope',
    fontWeight: FontWeight.w400,
    fontSize: 14,
    height: 1.5,
    color: CorazonColors.inkSoft,
  );

  static const TextStyle bodySmall = TextStyle(
    fontFamily: 'Manrope',
    fontWeight: FontWeight.w500,
    fontSize: 12,
    height: 1.45,
    color: CorazonColors.inkMuted,
  );

  static const TextStyle labelLarge = TextStyle(
    fontFamily: 'Manrope',
    fontWeight: FontWeight.w700,
    fontSize: 15,
    height: 1.2,
    letterSpacing: 0.1,
    color: CorazonColors.ink,
  );

  static const TextStyle labelMedium = TextStyle(
    fontFamily: 'Manrope',
    fontWeight: FontWeight.w600,
    fontSize: 13,
    height: 1.2,
    color: CorazonColors.inkSoft,
  );

  static const TextStyle labelSmall = TextStyle(
    fontFamily: 'Manrope',
    fontWeight: FontWeight.w700,
    fontSize: 10.5,
    height: 1.2,
    letterSpacing: 1.4,
    color: CorazonColors.inkMuted,
  );

  static const TextTheme textTheme = TextTheme(
    displayLarge: displayLarge,
    displayMedium: displayMedium,
    displaySmall: displaySmall,
    headlineLarge: headlineLarge,
    headlineMedium: headlineMedium,
    headlineSmall: headlineSmall,
    titleLarge: titleLarge,
    titleMedium: titleMedium,
    titleSmall: titleSmall,
    bodyLarge: bodyLarge,
    bodyMedium: bodyMedium,
    bodySmall: bodySmall,
    labelLarge: labelLarge,
    labelMedium: labelMedium,
    labelSmall: labelSmall,
  );
}

abstract final class AppTheme {
  static ThemeData get light {
    const colorScheme = ColorScheme.light(
      primary: CorazonColors.green,
      onPrimary: CorazonColors.cream,
      secondary: CorazonColors.red,
      onSecondary: CorazonColors.cream,
      tertiary: CorazonColors.gold,
      onTertiary: CorazonColors.ink,
      surface: CorazonColors.paperLight,
      onSurface: CorazonColors.ink,
      error: CorazonColors.coral,
      onError: Colors.white,
      outline: Color(0xFFC9AE8B),
      outlineVariant: Color(0xFFE2CDAA),
      surfaceContainerHighest: CorazonColors.paperDeep,
      surfaceContainerHigh: Color(0xFFF6E6CB),
      surfaceContainer: CorazonColors.paperLight,
      surfaceContainerLow: CorazonColors.paperLight,
      surfaceContainerLowest: CorazonColors.white,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: colorScheme,
      fontFamily: 'Manrope',
      textTheme: AppTypography.textTheme,
      scaffoldBackgroundColor: Colors.transparent,
      canvasColor: CorazonColors.paper,
      primaryColor: CorazonColors.green,
      dividerColor: CorazonColors.ink.withValues(alpha: 0.1),
      splashColor: CorazonColors.green.withValues(alpha: 0.14),
      highlightColor: CorazonColors.ink.withValues(alpha: 0.035),
      hoverColor: CorazonColors.ink.withValues(alpha: 0.045),
      iconTheme: const IconThemeData(color: CorazonColors.inkSoft, size: 22),
      dialogTheme: DialogThemeData(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        barrierColor: CorazonColors.greenDeep.withValues(alpha: 0.62),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        modalBackgroundColor: Colors.transparent,
        modalBarrierColor: CorazonColors.greenDeep.withValues(alpha: 0.62),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
      ),
      tooltipTheme: TooltipThemeData(
        waitDuration: const Duration(milliseconds: 500),
        decoration: BoxDecoration(
          color: CorazonColors.greenDeep,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: CorazonColors.gold.withValues(alpha: 0.35)),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: CorazonColors.ink.withValues(alpha: 0.28),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        textStyle: const TextStyle(
          fontFamily: 'Manrope',
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: CorazonColors.cream,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: CorazonColors.greenDeep,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: CorazonColors.gold.withValues(alpha: 0.32)),
        ),
        contentTextStyle: const TextStyle(
          fontFamily: 'Manrope',
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: CorazonColors.cream,
        ),
        insetPadding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          return states.contains(WidgetState.selected)
              ? CorazonColors.cream
              : CorazonColors.inkMuted;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          return states.contains(WidgetState.selected)
              ? CorazonColors.green
              : CorazonColors.ink.withValues(alpha: 0.12);
        }),
        trackOutlineColor: WidgetStateProperty.resolveWith((states) {
          return states.contains(WidgetState.selected)
              ? CorazonColors.green
              : CorazonColors.ink.withValues(alpha: 0.22);
        }),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: CorazonColors.green,
        selectionColor: CorazonColors.green.withValues(alpha: 0.25),
      ),
    );
  }
}
