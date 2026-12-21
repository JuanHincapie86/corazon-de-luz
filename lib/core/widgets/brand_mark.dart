import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/brand_shapes.dart';

/// Marca de «Corazón de Luz»: un corazón rojo —el corazón de Tuluá— dentro de
/// un medallón verde, con una chispa dorada y dos hojas de café.
class CorazonMark extends StatelessWidget {
  const CorazonMark({super.key, this.size = 34});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(painter: _CorazonMarkPainter()),
    );
  }
}

class _CorazonMarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final unit = size.shortestSide;

    // Sombra cálida y medallón verde.
    canvas.drawCircle(
      center + Offset(0, unit * 0.045),
      unit * 0.46,
      Paint()
        ..color = CorazonColors.cocoa.withValues(alpha: 0.25)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, unit * 0.07),
    );
    final medallion = Rect.fromCircle(center: center, radius: unit * 0.46);
    canvas.drawCircle(
      center,
      unit * 0.46,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[Color(0xFF2F7E5D), Color(0xFF143F33)],
        ).createShader(medallion),
    );
    canvas.drawCircle(
      center,
      unit * 0.46,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = unit * 0.055
        ..color = CorazonColors.goldLight.withValues(alpha: 0.9),
    );

    // Hojas de café en la base.
    final leafLeft = hojaPath(
      center + Offset(-unit * 0.06, unit * 0.3),
      center + Offset(-unit * 0.32, unit * 0.14),
      unit * 0.075,
    );
    final leafRight = hojaPath(
      center + Offset(unit * 0.06, unit * 0.3),
      center + Offset(unit * 0.32, unit * 0.14),
      unit * 0.075,
    );
    final leafPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: <Color>[Color(0xFF7DC28A), Color(0xFF2F7A56)],
      ).createShader(Rect.fromCircle(center: center, radius: unit * 0.46));
    canvas.drawPath(leafLeft, leafPaint);
    canvas.drawPath(leafRight, leafPaint);

    // Corazón.
    final heartCenter = center + Offset(0, unit * 0.02);
    final heart = corazonHeartPath(heartCenter, unit * 0.47);
    canvas.drawPath(
      heart,
      Paint()
        ..color = CorazonColors.orange.withValues(alpha: 0.55)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, unit * 0.045),
    );
    canvas.drawPath(
      heart,
      Paint()
        ..shader =
            const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: <Color>[
                Color(0xFFE7604E),
                Color(0xFFC8403A),
                Color(0xFF9A2B2B),
              ],
            ).createShader(
              Rect.fromCircle(center: heartCenter, radius: unit * 0.3),
            ),
    );
    canvas.drawPath(
      heart,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = unit * 0.02
        ..color = CorazonColors.cream.withValues(alpha: 0.35),
    );

    // Chispa dorada.
    final spark = destelloPath(
      heartCenter + Offset(unit * 0.02, -unit * 0.015),
      unit * 0.135,
    );
    canvas.drawPath(
      spark,
      Paint()
        ..color = CorazonColors.goldLight
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, unit * 0.035),
    );
    canvas.drawPath(spark, Paint()..color = const Color(0xFFFFE9A8));

    // Punto de luz.
    final orbit = Offset(
      center.dx + math.cos(-math.pi * 0.28) * unit * 0.36,
      center.dy + math.sin(-math.pi * 0.28) * unit * 0.36,
    );
    canvas.drawCircle(
      orbit,
      unit * 0.04,
      Paint()..color = CorazonColors.goldLight,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Logotipo con la marca, el nombre «Corazón de Luz» y el pie «Tuluá · Valle
/// del Cauca».
class CorazonLogo extends StatelessWidget {
  const CorazonLogo({
    super.key,
    this.fontSize = 19,
    this.showWordmark = true,
    this.showCaption = true,
  });

  final double fontSize;
  final bool showWordmark;
  final bool showCaption;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        CorazonMark(size: fontSize * 1.9),
        if (showWordmark) ...<Widget>[
          SizedBox(width: fontSize * 0.42),
          Flexible(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Corazón de Luz',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Caprasimo',
                    fontWeight: FontWeight.w400,
                    fontSize: fontSize,
                    letterSpacing: -0.2,
                    color: CorazonColors.ink,
                    height: 1.02,
                  ),
                ),
                if (showCaption) ...<Widget>[
                  const SizedBox(height: 2),
                  Text(
                    'TULUÁ · VALLE DEL CAUCA',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontWeight: FontWeight.w800,
                      fontSize: fontSize * 0.38,
                      letterSpacing: fontSize * 0.07,
                      color: CorazonColors.greenDeep,
                      height: 1.0,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}
