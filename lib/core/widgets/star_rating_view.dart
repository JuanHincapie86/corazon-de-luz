import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Estrellas de progreso con opción de aparición escalonada.
class StarRatingView extends StatefulWidget {
  const StarRatingView({
    super.key,
    required this.stars,
    this.maxStars = 3,
    this.size = 18,
    this.gap = 3,
    this.animateOnAppear = false,
    this.onDark = false,
    this.semanticLabel,
  }) : assert(stars >= 0 && stars <= maxStars);

  final int stars;
  final int maxStars;
  final double size;
  final double gap;
  final bool animateOnAppear;
  final bool onDark;
  final String? semanticLabel;

  @override
  State<StarRatingView> createState() => _StarRatingViewState();
}

class _StarRatingViewState extends State<StarRatingView>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;

  @override
  void initState() {
    super.initState();
    if (widget.animateOnAppear) {
      _controller = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 1500),
      )..forward();
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final label =
        widget.semanticLabel ??
        '${widget.stars} de ${widget.maxStars} estrellas';
    return Semantics(
      label: label,
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            for (var index = 0; index < widget.maxStars; index++)
              Padding(
                padding: EdgeInsets.only(
                  right: index == widget.maxStars - 1 ? 0 : widget.gap,
                ),
                child: _buildStar(index),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildStar(int index) {
    final star = _StarShape(
      key: ValueKey<int>(index),
      size: widget.size,
      filled: index < widget.stars,
      onDark: widget.onDark,
    );
    final controller = _controller;
    if (controller == null) return star;

    final start = (index * 0.16).clamp(0.0, 0.7);
    final end = (start + 0.48).clamp(0.0, 1.0);
    final animation = CurvedAnimation(
      parent: controller,
      curve: Interval(start, end, curve: Curves.easeOutBack),
    );
    return FadeTransition(
      opacity: animation,
      child: ScaleTransition(
        scale: Tween<double>(begin: 0.2, end: 1).animate(animation),
        child: star,
      ),
    );
  }
}

class _StarShape extends StatelessWidget {
  const _StarShape({
    super.key,
    required this.size,
    required this.filled,
    required this.onDark,
  });

  final double size;
  final bool filled;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: _StarPainter(filled: filled, size: size, onDark: onDark),
      ),
    );
  }
}

class _StarPainter extends CustomPainter {
  const _StarPainter({
    required this.filled,
    required this.size,
    required this.onDark,
  });

  final bool filled;
  final double size;
  final bool onDark;

  @override
  void paint(Canvas canvas, Size canvasSize) {
    final center = Offset(canvasSize.width / 2, canvasSize.height / 2);
    final outer = size * 0.46;
    final inner = outer * 0.46;
    final path = Path();
    for (var i = 0; i < 10; i++) {
      final radius = i.isEven ? outer : inner;
      final angle = -math.pi / 2 + i * math.pi / 5;
      final point = Offset(
        center.dx + math.cos(angle) * radius,
        center.dy + math.sin(angle) * radius,
      );
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    path.close();

    if (!filled) {
      final emptyFill = onDark
          ? Colors.white.withValues(alpha: 0.08)
          : CorazonColors.ink.withValues(alpha: 0.06);
      final emptyStroke = onDark
          ? Colors.white.withValues(alpha: 0.28)
          : CorazonColors.ink.withValues(alpha: 0.22);
      canvas.drawPath(
        path,
        Paint()
          ..color = emptyFill
          ..style = PaintingStyle.fill,
      );
      canvas.drawPath(
        path,
        Paint()
          ..color = emptyStroke
          ..style = PaintingStyle.stroke
          ..strokeWidth = size * 0.055
          ..strokeJoin = StrokeJoin.round,
      );
      return;
    }

    // Halo cálido.
    canvas.drawCircle(
      center,
      outer * 1.25,
      Paint()
        ..color = CorazonColors.gold.withValues(alpha: 0.24)
        ..maskFilter = ui.MaskFilter.blur(ui.BlurStyle.normal, size * 0.22),
    );

    final gradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: onDark
          ? const <Color>[Color(0xFFFFF1C9), Color(0xFFFFD183)]
          : const <Color>[
              Color(0xFFFFDE8E),
              Color(0xFFE2A23A),
              Color(0xFFB8781E),
            ],
    ).createShader(Rect.fromCircle(center: center, radius: outer));
    canvas.drawPath(path, Paint()..shader = gradient);
    canvas.drawPath(
      path,
      Paint()
        ..color = onDark
            ? Colors.white.withValues(alpha: 0.5)
            : CorazonColors.goldDeep.withValues(alpha: 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = size * 0.035
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant _StarPainter oldDelegate) =>
      oldDelegate.filled != filled ||
      oldDelegate.size != size ||
      oldDelegate.onDark != onDark;
}
