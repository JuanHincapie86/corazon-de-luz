import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/tile.dart';
import 'tile_painter.dart';

/// Pieza interactiva del tablero.
///
/// Gestiona la rotación animada, el foco de teclado, la escala al pulsar y el
/// anillo de pista. La fuente y los faroles son piezas ancladas: no responden
/// al toque, pero siguen mostrando su estado de luz.
class PuzzleTile extends StatefulWidget {
  const PuzzleTile({
    super.key,
    required this.type,
    required this.turns,
    required this.powered,
    required this.accent,
    required this.canRotate,
    required this.onTap,
    required this.semanticLabel,
    this.pulse,
    this.highlighted = false,
    this.hintToken = 0,
  });

  final TileType type;

  /// Vueltas acumuladas (no módulo 4) para animar siempre en sentido horario.
  final int turns;
  final bool powered;
  final Color accent;
  final bool canRotate;
  final VoidCallback onTap;
  final String semanticLabel;
  final Animation<double>? pulse;
  final bool highlighted;
  final int hintToken;

  @override
  State<PuzzleTile> createState() => _PuzzleTileState();
}

class _PuzzleTileState extends State<PuzzleTile> {
  bool _pressed = false;
  bool _hovered = false;
  bool _focused = false;

  void _handleTap() {
    if (widget.canRotate) widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final rotateDuration = reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 320);
    final scaleDuration = reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 120);

    Widget art = AnimatedRotation(
      turns: widget.turns / 4,
      duration: rotateDuration,
      curve: Curves.easeOutBack,
      child: CustomPaint(
        painter: TilePainter(
          type: widget.type,
          powered: widget.powered,
          accent: widget.accent,
          pulse: widget.powered ? widget.pulse : null,
        ),
        child: const SizedBox.expand(),
      ),
    );

    art = AnimatedScale(
      scale: widget.canRotate
          ? (_pressed
                ? 0.92
                : _hovered
                ? 1.025
                : 1)
          : 1,
      duration: scaleDuration,
      curve: Curves.easeOut,
      child: art,
    );

    if (widget.canRotate) {
      art = FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        onShowHoverHighlight: (value) {
          if (mounted && value != _hovered) setState(() => _hovered = value);
        },
        onShowFocusHighlight: (value) {
          if (mounted && value != _focused) setState(() => _focused = value);
        },
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              _handleTap();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) {
            if (widget.canRotate) setState(() => _pressed = true);
          },
          onTapUp: (_) {
            if (_pressed) setState(() => _pressed = false);
          },
          onTapCancel: () {
            if (_pressed) setState(() => _pressed = false);
          },
          onTap: _handleTap,
          child: art,
        ),
      );
    }

    final content = Stack(
      fit: StackFit.expand,
      children: <Widget>[
        art,
        if (widget.canRotate && _hovered)
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: _OutlineRingPainter(
                  color: CorazonColors.goldLight.withValues(alpha: 0.8),
                  strokeWidth: 1.4,
                ),
              ),
            ),
          ),
        if (widget.canRotate && _focused)
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: _OutlineRingPainter(
                  color: widget.accent.withValues(alpha: 0.95),
                  strokeWidth: 1.8,
                ),
              ),
            ),
          ),
        if (widget.highlighted)
          Positioned.fill(
            child: IgnorePointer(
              child: _HintPulse(key: ValueKey<int>(widget.hintToken)),
            ),
          ),
      ],
    );

    return Semantics(
      container: true,
      button: widget.canRotate,
      enabled: widget.canRotate ? true : null,
      label: widget.semanticLabel,
      onTap: widget.canRotate ? _handleTap : null,
      hint: widget.canRotate
          ? 'Toca para girar en sentido horario. También puedes usar Intro o Espacio.'
          : null,
      child: ExcludeSemantics(child: content),
    );
  }
}

class _OutlineRingPainter extends CustomPainter {
  const _OutlineRingPainter({required this.color, required this.strokeWidth});

  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final rect = Rect.fromLTWH(s * 0.02, s * 0.02, s * 0.96, s * 0.96);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, Radius.circular(s * 0.26)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(covariant _OutlineRingPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.strokeWidth != strokeWidth;
}

class _HintPulse extends StatefulWidget {
  const _HintPulse({super.key});

  @override
  State<_HintPulse> createState() => _HintPulseState();
}

class _HintPulseState extends State<_HintPulse>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          painter: _HintRingPainter(
            progress: Curves.easeInOut.transform(_controller.value),
          ),
        );
      },
    );
  }
}

class _HintRingPainter extends CustomPainter {
  const _HintRingPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final rect = Rect.fromLTWH(s * 0.018, s * 0.018, s * 0.964, s * 0.964);
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(s * 0.265));
    final alpha = 0.55 + 0.45 * progress;

    canvas.drawRRect(
      rrect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * (0.07 + 0.03 * progress)
        ..color = CorazonColors.gold.withValues(alpha: 0.42 * alpha)
        ..maskFilter = ui.MaskFilter.blur(ui.BlurStyle.normal, s * 0.035),
    );
    canvas.drawRRect(
      rrect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * (0.042 + 0.015 * progress)
        ..color = CorazonColors.gold.withValues(alpha: alpha),
    );
    canvas.drawRRect(
      rrect.deflate(s * 0.06),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.018
        ..color = Colors.white.withValues(alpha: 0.32 * alpha),
    );
  }

  @override
  bool shouldRepaint(covariant _HintRingPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
