import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Marca de Lumen: una chispa de cuatro puntas orbitada por un anillo.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 34});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(painter: _BrandMarkPainter()),
    );
  }
}

class _BrandMarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final unit = size.shortestSide;

    canvas.drawCircle(
      center,
      unit * 0.5,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            LumenColors.aqua.withValues(alpha: 0.24),
            LumenColors.iris.withValues(alpha: 0.12),
            Colors.transparent,
          ],
          stops: const <double>[0, 0.6, 1],
        ).createShader(Rect.fromCircle(center: center, radius: unit * 0.5)),
    );

    final ringRect = Rect.fromCircle(center: center, radius: unit * 0.36);
    canvas.drawArc(
      ringRect,
      -math.pi * 0.85,
      math.pi * 1.55,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = unit * 0.055
        ..strokeCap = StrokeCap.round
        ..color = LumenColors.aqua.withValues(alpha: 0.75),
    );
    canvas.drawArc(
      ringRect,
      math.pi * 0.92,
      math.pi * 0.55,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = unit * 0.055
        ..strokeCap = StrokeCap.round
        ..color = LumenColors.gold.withValues(alpha: 0.95),
    );

    // Chispa de cuatro puntas.
    final outer = unit * 0.29;
    final inner = unit * 0.075;
    final spark = Path();
    for (var i = 0; i < 8; i++) {
      final radius = i.isEven ? outer : inner;
      final angle = -math.pi / 2 + i * math.pi / 4;
      final point = Offset(
        center.dx + math.cos(angle) * radius,
        center.dy + math.sin(angle) * radius,
      );
      if (i == 0) {
        spark.moveTo(point.dx, point.dy);
      } else {
        spark.lineTo(point.dx, point.dy);
      }
    }
    spark.close();

    canvas.drawPath(
      spark,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xFFFFF7E2), Color(0xFFFFD58E)],
        ).createShader(Rect.fromCircle(center: center, radius: outer)),
    );

    // Punto orbital.
    final orbit = Offset(
      center.dx + math.cos(-math.pi * 0.2) * unit * 0.36,
      center.dy + math.sin(-math.pi * 0.2) * unit * 0.36,
    );
    canvas.drawCircle(orbit, unit * 0.05, Paint()..color = LumenColors.gold);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Logotipo con marca y palabra LUMEN.
class LumenLogo extends StatelessWidget {
  const LumenLogo({super.key, this.fontSize = 18, this.showWordmark = true});

  final double fontSize;
  final bool showWordmark;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        BrandMark(size: fontSize * 1.85),
        if (showWordmark) ...<Widget>[
          SizedBox(width: fontSize * 0.35),
          Text(
            'LUMEN',
            style: TextStyle(
              fontFamily: 'Outfit',
              fontWeight: FontWeight.w600,
              fontSize: fontSize,
              letterSpacing: fontSize * 0.34,
              color: LumenColors.textPrimary,
              height: 1,
            ),
          ),
        ],
      ],
    );
  }
}
