import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import 'paper_panel.dart';

/// Diálogo de papel compartido por ajustes, ayuda y confirmaciones.
Future<T?> showCorazonDialog<T>(
  BuildContext context, {
  required Widget child,
  bool barrierDismissible = true,
}) {
  return showDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierColor: CorazonColors.greenDeep.withValues(alpha: 0.62),
    builder: (dialogContext) {
      return Dialog(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: SingleChildScrollView(
            child: PaperPanel(
              blur: true,
              borderRadius: 28,
              padding: const EdgeInsets.all(24),
              borderColor: const Color(0xFFD2AF7D),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: <Color>[
                  Color(0xFFFFFAF0),
                  Color(0xFFF9EAD2),
                  Color(0xFFF3DEC0),
                ],
              ),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: CorazonColors.cocoa.withValues(alpha: 0.3),
                  blurRadius: 48,
                  offset: const Offset(0, 24),
                ),
                BoxShadow(
                  color: CorazonColors.gold.withValues(alpha: 0.16),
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
