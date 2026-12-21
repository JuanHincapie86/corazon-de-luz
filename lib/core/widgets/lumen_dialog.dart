import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import 'glass_panel.dart';

/// Diálogo de vidrio compartido por ajustes, ayuda y confirmaciones.
Future<T?> showLumenDialog<T>(
  BuildContext context, {
  required Widget child,
  bool barrierDismissible = true,
}) {
  return showDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierColor: LumenColors.night.withValues(alpha: 0.72),
    builder: (dialogContext) {
      return Dialog(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: SingleChildScrollView(
            child: GlassPanel(
              blur: true,
              borderRadius: 28,
              padding: const EdgeInsets.all(24),
              borderColor: Colors.white.withValues(alpha: 0.14),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: <Color>[
                  Color(0xF21A2249),
                  Color(0xF2141A3A),
                  Color(0xF21C1642),
                ],
              ),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.5),
                  blurRadius: 48,
                  offset: const Offset(0, 24),
                ),
                BoxShadow(
                  color: LumenColors.aqua.withValues(alpha: 0.09),
                  blurRadius: 60,
                  spreadRadius: 2,
                ),
              ],
              child: child,
            ),
          ),
        ),
      );
    },
  );
}
