import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Escala tipográfica: Fraunces (serif cálida) para títulos y Outfit para UI.
abstract final class AppTypography {
  static const TextStyle displayLarge = TextStyle(
    fontFamily: 'Fraunces',
    fontWeight: FontWeight.w600,
    fontSize: 58,
    height: 1.02,
    letterSpacing: -1.6,
    color: LumenColors.textPrimary,
  );

  static const TextStyle displayMedium = TextStyle(
    fontFamily: 'Fraunces',
    fontWeight: FontWeight.w600,
    fontSize: 44,
    height: 1.06,
    letterSpacing: -1.0,
    color: LumenColors.textPrimary,
  );

  static const TextStyle displaySmall = TextStyle(
    fontFamily: 'Fraunces',
    fontWeight: FontWeight.w600,
    fontSize: 34,
    height: 1.12,
    letterSpacing: -0.5,
    color: LumenColors.textPrimary,
  );

  static const TextStyle headlineLarge = TextStyle(
    fontFamily: 'Fraunces',
    fontWeight: FontWeight.w600,
    fontSize: 28,
    height: 1.16,
    letterSpacing: -0.3,
    color: LumenColors.textPrimary,
  );

  static const TextStyle headlineMedium = TextStyle(
    fontFamily: 'Fraunces',
    fontWeight: FontWeight.w600,
    fontSize: 24,
    height: 1.2,
    color: LumenColors.textPrimary,
  );

  static const TextStyle headlineSmall = TextStyle(
    fontFamily: 'Fraunces',
    fontWeight: FontWeight.w500,
    fontSize: 21,
    height: 1.25,
    color: LumenColors.textPrimary,
  );

  static const TextStyle titleLarge = TextStyle(
    fontFamily: 'Outfit',
    fontWeight: FontWeight.w600,
    fontSize: 20,
    height: 1.25,
    color: LumenColors.textPrimary,
  );

  static const TextStyle titleMedium = TextStyle(
    fontFamily: 'Outfit',
    fontWeight: FontWeight.w600,
    fontSize: 16,
    height: 1.3,
    color: LumenColors.textPrimary,
  );

  static const TextStyle titleSmall = TextStyle(
    fontFamily: 'Outfit',
    fontWeight: FontWeight.w600,
    fontSize: 14,
    height: 1.3,
    color: LumenColors.textPrimary,
  );

  static const TextStyle bodyLarge = TextStyle(
    fontFamily: 'Outfit',
    fontWeight: FontWeight.w400,
    fontSize: 16,
    height: 1.55,
    color: LumenColors.textSecondary,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontFamily: 'Outfit',
    fontWeight: FontWeight.w400,
    fontSize: 14,
    height: 1.5,
    color: LumenColors.textSecondary,
  );

  static const TextStyle bodySmall = TextStyle(
    fontFamily: 'Outfit',
    fontWeight: FontWeight.w400,
    fontSize: 12,
    height: 1.45,
    color: LumenColors.textMuted,
  );

  static const TextStyle labelLarge = TextStyle(
    fontFamily: 'Outfit',
    fontWeight: FontWeight.w600,
    fontSize: 15,
    height: 1.2,
    letterSpacing: 0.1,
    color: LumenColors.textPrimary,
  );

  static const TextStyle labelMedium = TextStyle(
    fontFamily: 'Outfit',
    fontWeight: FontWeight.w500,
    fontSize: 13,
    height: 1.2,
    color: LumenColors.textSecondary,
  );

  static const TextStyle labelSmall = TextStyle(
    fontFamily: 'Outfit',
    fontWeight: FontWeight.w600,
    fontSize: 11,
    height: 1.2,
    letterSpacing: 1.6,
    color: LumenColors.textMuted,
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
  static ThemeData get dark {
    const colorScheme = ColorScheme.dark(
      primary: LumenColors.aqua,
      onPrimary: LumenColors.ink,
      secondary: LumenColors.iris,
      onSecondary: LumenColors.ink,
      tertiary: LumenColors.rose,
      onTertiary: LumenColors.ink,
      surface: LumenColors.surface,
      onSurface: LumenColors.textPrimary,
      error: LumenColors.coral,
      onError: LumenColors.ink,
      outline: LumenColors.outline,
      outlineVariant: Color(0xFF252D5A),
      surfaceContainerHighest: LumenColors.surfaceHigh,
      surfaceContainerHigh: Color(0xFF161D40),
      surfaceContainer: Color(0xFF13193A),
      surfaceContainerLow: Color(0xFF101633),
      surfaceContainerLowest: LumenColors.night,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      fontFamily: 'Outfit',
      textTheme: AppTypography.textTheme,
      scaffoldBackgroundColor: Colors.transparent,
      canvasColor: LumenColors.night,
      primaryColor: LumenColors.aqua,
      dividerColor: Colors.white.withValues(alpha: 0.08),
      splashColor: LumenColors.aqua.withValues(alpha: 0.12),
      highlightColor: Colors.white.withValues(alpha: 0.04),
      hoverColor: Colors.white.withValues(alpha: 0.05),
      iconTheme: const IconThemeData(
        color: LumenColors.textSecondary,
        size: 22,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        barrierColor: LumenColors.night.withValues(alpha: 0.74),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        modalBackgroundColor: Colors.transparent,
        modalBarrierColor: LumenColors.night.withValues(alpha: 0.72),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
      ),
      tooltipTheme: TooltipThemeData(
        waitDuration: const Duration(milliseconds: 500),
        decoration: BoxDecoration(
          color: LumenColors.surfaceHigh,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.35),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        textStyle: const TextStyle(
          fontFamily: 'Outfit',
          fontSize: 12,
          color: LumenColors.textPrimary,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xF21A2249),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: Colors.white.withValues(alpha: 0.12)),
        ),
        contentTextStyle: const TextStyle(
          fontFamily: 'Outfit',
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: LumenColors.textPrimary,
        ),
        insetPadding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          return states.contains(WidgetState.selected)
              ? LumenColors.ink
              : LumenColors.textSecondary;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          return states.contains(WidgetState.selected)
              ? LumenColors.aqua
              : Colors.white.withValues(alpha: 0.1);
        }),
        trackOutlineColor: WidgetStateProperty.resolveWith((states) {
          return states.contains(WidgetState.selected)
              ? LumenColors.aqua
              : Colors.white.withValues(alpha: 0.18);
        }),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: LumenColors.aqua,
        selectionColor: LumenColors.aqua.withValues(alpha: 0.25),
      ),
    );
  }
}
