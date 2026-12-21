import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

/// Panel de vidrio translúcido con borde fino y sombra suave.
///
/// Por rendimiento, el desenfoque real ([blur]) se reserva para diálogos y
/// paneles flotantes; las tarjetas usan una superficie translúcida ligera.
class GlassPanel extends StatelessWidget {
  const GlassPanel({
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
            LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: <Color>[
                Colors.white.withValues(alpha: 0.085),
                Colors.white.withValues(alpha: 0.035),
              ],
            ),
        border: Border.all(
          color: borderColor ?? Colors.white.withValues(alpha: 0.11),
        ),
        boxShadow:
            boxShadow ??
            <BoxShadow>[
              BoxShadow(
                color: const Color(0xFF02040E).withValues(alpha: 0.32),
                blurRadius: 28,
                offset: const Offset(0, 14),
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
          filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
          child: panel,
        ),
      );
    }

    return panel;
  }
}
