import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Panel de papel crema con borde cálido y sombra suave, el soporte visual de
/// «Corazón de Luz». Sustituye al vidrio translúcido por una superficie más
/// artesanal, como una postal o una baldoza pintada a mano.
///
/// El desenfoque real ([blur]) se reserva para diálogos y superposiciones.
class PaperPanel extends StatelessWidget {
  const PaperPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.borderRadius = 24,
    this.blur = false,
    this.gradient,
    this.borderColor,
    this.boxShadow,
    this.clipBehavior = Clip.none,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final bool blur;
  final Gradient? gradient;
  final Color? borderColor;
  final List<BoxShadow>? boxShadow;
  final Clip clipBehavior;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius);
    Widget panel = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient:
            gradient ??
            const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: <Color>[Color(0xFFFFF9ED), Color(0xFFF8E8CE)],
            ),
        border: Border.all(
          color: borderColor ?? const Color(0xFFD8B88A),
          width: 1.1,
        ),
        boxShadow:
            boxShadow ??
            <BoxShadow>[
              BoxShadow(
                color: CorazonColors.cocoa.withValues(alpha: 0.16),
                blurRadius: 28,
                offset: const Offset(0, 14),
              ),
              BoxShadow(
                color: Colors.white.withValues(alpha: 0.55),
                blurRadius: 0,
                offset: const Offset(0, -1),
              ),
            ],
      ),
      child: Padding(padding: padding, child: child),
    );

    if (blur) {
      panel = ClipRRect(
        borderRadius: radius,
        clipBehavior: clipBehavior,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: panel,
        ),
      );
    }

    return panel;
  }
}
