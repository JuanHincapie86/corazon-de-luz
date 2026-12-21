import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/brand_shapes.dart';

/// Fondo de «Corazón de Luz»: un atardecer sobre el valle de Tuluá, con el sol
/// de feria, la cordillera, el río, nubes de papel y ramas de café y cacao.
///
/// Se mantiene detrás de todas las rutas para dar continuidad a la experiencia.
class ValleBackground extends StatefulWidget {
  const ValleBackground({super.key, this.motionEnabled = true});

  final bool motionEnabled;

  @override
  State<ValleBackground> createState() => _ValleBackgroundState();
}

class _ValleBackgroundState extends State<ValleBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 44),
      value: 0.18,
    );
    if (widget.motionEnabled) _controller.repeat();
  }

  @override
  void didUpdateWidget(covariant ValleBackground oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.motionEnabled == oldWidget.motionEnabled) return;
    if (widget.motionEnabled) {
      _controller.repeat();
    } else {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: CustomPaint(
        painter: _VallePainter(_controller),
        isComplex: true,
        willChange: widget.motionEnabled,
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _CloudSpec {
  const _CloudSpec(
    this.x,
    this.y,
    this.scale,
    this.phase,
    this.color,
    this.alpha,
  );

  final double x;
  final double y;
  final double scale;
  final double phase;
  final Color color;
  final double alpha;
}

class _MoteSpec {
  const _MoteSpec(
    this.x,
    this.y,
    this.driftX,
    this.driftY,
    this.speed,
    this.phase,
    this.size,
  );

  final double x;
  final double y;
  final double driftX;
  final double driftY;
  final double speed;
  final double phase;
  final double size;
}

class _BirdSpec {
  const _BirdSpec(this.x, this.y, this.scale, this.speed, this.phase);

  final double x;
  final double y;
  final double scale;
  final double speed;
  final double phase;
}

class _ButterflySpec {
  const _ButterflySpec(
    this.x,
    this.y,
    this.rx,
    this.ry,
    this.speed,
    this.phase,
    this.size,
    this.color,
    this.tilt,
  );

  final double x;
  final double y;
  final double rx;
  final double ry;
  final double speed;
  final double phase;
  final double size;
  final Color color;
  final double tilt;
}

class _VallePainter extends CustomPainter {
  _VallePainter(this.animation) : super(repaint: animation);

  final Animation<double> animation;

  static const List<Color> _skyColors = <Color>[
    Color(0xFFFAEDD4),
    Color(0xFFF8E0BD),
    Color(0xFFF4CB98),
    Color(0xFFEFB078),
    Color(0xFFE99A68),
  ];

  static const List<_CloudSpec> _clouds = <_CloudSpec>[
    _CloudSpec(0.16, 0.24, 1.15, 0.2, Color(0xFFFFF6E7), 0.62),
    _CloudSpec(0.62, 0.34, 0.85, 1.6, Color(0xFFFFF2DF), 0.5),
    _CloudSpec(0.4, 0.11, 0.72, 2.8, Color(0xFFFBE3C6), 0.52),
    _CloudSpec(0.94, 0.46, 0.9, 4.0, Color(0xFFFFF1DD), 0.48),
    _CloudSpec(0.07, 0.5, 0.7, 5.1, Color(0xFFF8D7B5), 0.42),
  ];

  static const List<_MoteSpec> _motes = <_MoteSpec>[
    _MoteSpec(0.1, 0.38, 0.022, 0.03, 0.4, 0.2, 2.4),
    _MoteSpec(0.24, 0.62, 0.018, 0.025, 0.52, 1.4, 2.0),
    _MoteSpec(0.36, 0.44, 0.02, 0.034, 0.36, 2.6, 2.8),
    _MoteSpec(0.48, 0.3, 0.024, 0.022, 0.48, 3.4, 2.0),
    _MoteSpec(0.56, 0.56, 0.016, 0.03, 0.58, 4.5, 2.6),
    _MoteSpec(0.68, 0.4, 0.02, 0.026, 0.44, 5.4, 2.2),
    _MoteSpec(0.78, 0.62, 0.022, 0.022, 0.5, 0.9, 3.0),
    _MoteSpec(0.88, 0.3, 0.018, 0.03, 0.38, 2.1, 2.0),
    _MoteSpec(0.92, 0.54, 0.02, 0.026, 0.46, 3.9, 2.6),
    _MoteSpec(0.3, 0.78, 0.024, 0.022, 0.54, 1.9, 2.2),
    _MoteSpec(0.72, 0.8, 0.02, 0.026, 0.42, 5.8, 2.4),
    _MoteSpec(0.04, 0.66, 0.018, 0.022, 0.34, 2.4, 1.9),
    _MoteSpec(0.6, 0.15, 0.02, 0.02, 0.5, 0.6, 1.8),
    _MoteSpec(0.44, 0.72, 0.016, 0.024, 0.62, 4.8, 2.3),
  ];

  static const List<_BirdSpec> _birds = <_BirdSpec>[
    _BirdSpec(0.02, 0.22, 0.9, 0.66, 0.2),
    _BirdSpec(0.2, 0.17, 0.65, 0.78, 1.6),
    _BirdSpec(0.36, 0.27, 0.8, 0.61, 2.9),
    _BirdSpec(0.53, 0.2, 0.55, 0.74, 4.1),
    _BirdSpec(0.72, 0.29, 0.7, 0.69, 5.2),
  ];

  static const List<_ButterflySpec> _butterflies = <_ButterflySpec>[
    _ButterflySpec(
      0.12,
      0.91,
      0.04,
      0.022,
      0.78,
      0.2,
      0.014,
      CorazonColors.gold,
      0.18,
    ),
    _ButterflySpec(
      0.88,
      0.89,
      0.045,
      0.025,
      0.64,
      1.7,
      0.013,
      CorazonColors.river,
      -0.14,
    ),
    _ButterflySpec(
      0.55,
      0.96,
      0.04,
      0.02,
      0.7,
      3.1,
      0.012,
      CorazonColors.red,
      0.1,
    ),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final w = size.width;
    final h = size.height;
    final rect = Offset.zero & size;
    final time = animation.value * math.pi * 2;
    final shortest = size.shortestSide;

    // 1. Cielo de atardecer.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: _skyColors,
          stops: <double>[0, 0.3, 0.58, 0.8, 1],
        ).createShader(rect),
    );

    // 2. Sol de feria con halo y rayos que giran muy despacio.
    final sunCenter = Offset(w * 0.83, h * 0.15);
    final sunRadius = (shortest * 0.17).clamp(50.0, 116.0).toDouble();
    _paintSun(canvas, sunCenter, sunRadius, time);

    // 3. Nubes de papel y pájaros.
    for (final cloud in _clouds) {
      final drift = math.sin(time * 0.16 + cloud.phase) * w * 0.03;
      _paintCloud(
        canvas,
        Offset(w * cloud.x + drift, h * cloud.y),
        shortest * 0.09 * cloud.scale,
        cloud.color.withValues(alpha: cloud.alpha),
      );
    }
    for (final bird in _birds) {
      final progress = (animation.value * bird.speed + bird.x) % 1.0;
      final bx = -0.08 + 1.16 * progress;
      final by =
          bird.y +
          math.sin(progress * math.pi * 3 + bird.phase) * 0.012 +
          math.sin(time * bird.speed + bird.phase) * 0.006;
      _paintBird(
        canvas,
        Offset(bx * w, by * h),
        shortest * 0.018 * bird.scale,
        CorazonColors.inkSoft.withValues(alpha: 0.36),
        time * 2.1 + bird.phase,
      );
    }

    // 4. Cordillera lejana con nieve en las cumbres.
    final farRidge = <Offset>[
      Offset(-0.05 * w, 0.775 * h),
      Offset(0.04 * w, 0.72 * h),
      Offset(0.12 * w, 0.75 * h),
      Offset(0.22 * w, 0.67 * h),
      Offset(0.31 * w, 0.725 * h),
      Offset(0.41 * w, 0.65 * h),
      Offset(0.5 * w, 0.71 * h),
      Offset(0.59 * w, 0.685 * h),
      Offset(0.69 * w, 0.735 * h),
      Offset(0.79 * w, 0.69 * h),
      Offset(0.9 * w, 0.725 * h),
      Offset(1.05 * w, 0.675 * h),
    ];
    final farPath = _mountainPath(farRidge, w, h);
    canvas.drawPath(
      farPath,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xFFB6CEBC), Color(0xFFD8D0B5)],
        ).createShader(Rect.fromLTWH(0, 0.5 * h, w, h * 0.5)),
    );
    // Cumbres nevadas.
    _paintSnowCap(canvas, Offset(0.41 * w, 0.65 * h), shortest * 0.048, w, h);
    _paintSnowCap(canvas, Offset(0.59 * w, 0.685 * h), shortest * 0.036, w, h);
    _paintSnowCap(canvas, Offset(0.22 * w, 0.67 * h), shortest * 0.034, w, h);

    // 5. Colinas medias y valle cercano.
    final middleHills = <Offset>[
      Offset(-0.05 * w, 0.83 * h),
      Offset(0.12 * w, 0.8 * h),
      Offset(0.28 * w, 0.825 * h),
      Offset(0.46 * w, 0.79 * h),
      Offset(0.64 * w, 0.82 * h),
      Offset(0.82 * w, 0.79 * h),
      Offset(1.05 * w, 0.82 * h),
    ];
    canvas.drawPath(
      _hillPath(middleHills, w, h),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xFF93B9A0), Color(0xFF7BA78E)],
        ).createShader(Rect.fromLTWH(0, 0.68 * h, w, h * 0.32)),
    );

    // La rueda de la Feria de Tuluá asoma entre las colinas.
    _paintFerrisWheel(
      canvas,
      Offset(w * 0.775, h * 0.795),
      (shortest * 0.072).clamp(26.0, 62.0).toDouble(),
      time,
    );

    final nearHills = <Offset>[
      Offset(-0.05 * w, 0.89 * h),
      Offset(0.14 * w, 0.865 * h),
      Offset(0.36 * w, 0.885 * h),
      Offset(0.54 * w, 0.86 * h),
      Offset(0.74 * w, 0.885 * h),
      Offset(0.92 * w, 0.865 * h),
      Offset(1.05 * w, 0.88 * h),
    ];
    canvas.drawPath(
      _hillPath(nearHills, w, h),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xFF60947A), Color(0xFF4C8068)],
        ).createShader(Rect.fromLTWH(0, 0.77 * h, w, h * 0.23)),
    );

    // 6. Río Tuluá: cinta turquesa que baja del valle.
    final riverBounds = _paintRiver(canvas, size, time);

    // 7. Palmas y guadua en las laderas.
    _paintPalm(
      canvas,
      Offset(w * 0.075, h * 0.945),
      h * 0.19,
      time,
      0.6,
      w * 0.010,
      CorazonColors.greenDeep.withValues(alpha: 0.62),
    );
    _paintPalm(
      canvas,
      Offset(w * 0.95, h * 0.935),
      h * 0.16,
      time,
      2.3,
      -w * 0.008,
      CorazonColors.greenDeep.withValues(alpha: 0.56),
    );

    // 8. Suelo y follaje de café y cacao en las esquinas.
    final ground = Path()
      ..moveTo(0, h * 0.94)
      ..quadraticBezierTo(w * 0.3, h * 0.905, w * 0.55, h * 0.935)
      ..quadraticBezierTo(w * 0.82, h * 0.96, w, h * 0.925)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      ground,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xFF40745E), Color(0xFF2C5949)],
        ).createShader(Rect.fromLTWH(0, 0.86 * h, w, h * 0.14)),
    );

    _paintFoliage(canvas, size, time, left: true);
    _paintFoliage(canvas, size, time, left: false);

    // Veladura de papel para que el texto siempre respire sobre el paisaje.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            Color(0x00FFF8EA),
            Color(0x52FFF8EA),
            Color(0x80FFF8EA),
          ],
          stops: <double>[0.46, 0.78, 1],
        ).createShader(rect),
    );

    // 9. Luciérnagas doradas.
    for (final mote in _motes) {
      final x = mote.x + mote.driftX * math.sin(time * mote.speed + mote.phase);
      final y =
          mote.y + mote.driftY * math.cos(time * mote.speed * 0.8 + mote.phase);
      final center = Offset(x * w, y * h);
      final pulse = 0.6 + 0.4 * math.sin(time * mote.speed * 2.2 + mote.phase);
      final radius = mote.size * (shortest / 420).clamp(0.9, 1.8).toDouble();
      canvas.drawCircle(
        center,
        radius * 5.2,
        Paint()
          ..shader = RadialGradient(
            colors: <Color>[
              CorazonColors.gold.withValues(alpha: 0.36 * pulse),
              CorazonColors.gold.withValues(alpha: 0),
            ],
          ).createShader(Rect.fromCircle(center: center, radius: radius * 5.2)),
      );
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..color = CorazonColors.goldLight.withValues(alpha: 0.84 * pulse),
      );
    }

    // 10. Mariposas que revolotean entre el café y el cacao.
    for (final butterfly in _butterflies) {
      final x =
          butterfly.x +
          math.sin(time * butterfly.speed + butterfly.phase) * butterfly.rx;
      final y =
          butterfly.y +
          math.cos(time * butterfly.speed * 1.3 + butterfly.phase * 0.7) *
              butterfly.ry;
      _paintButterfly(
        canvas,
        Offset(x * w, y * h),
        (shortest * butterfly.size).clamp(6.0, 15.0).toDouble(),
        butterfly.color,
        butterfly.tilt +
            math.sin(time * butterfly.speed * 2 + butterfly.phase) * 0.25,
        time,
        butterfly.phase,
      );
    }

    // 11. Grano de papel y viñeta cálida.
    final random = math.Random(2277);
    final grain = Paint();
    for (var i = 0; i < 130; i++) {
      grain.color = (i.isEven ? CorazonColors.cocoa : Colors.white).withValues(
        alpha: 0.025 + random.nextDouble() * 0.035,
      );
      canvas.drawCircle(
        Offset(random.nextDouble() * w, random.nextDouble() * h),
        0.6 + random.nextDouble() * 1.2,
        grain,
      );
    }
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          radius: 1.08,
          colors: <Color>[
            Colors.transparent,
            CorazonColors.cocoa.withValues(alpha: 0.14),
          ],
          stops: const <double>[0.62, 1],
        ).createShader(rect),
    );

    // Resplandor del río (se dibuja aparte para reutilizar su geometría).
    _paintRiverGlints(canvas, size, time, riverBounds);
  }

  // ── Cielo ─────────────────────────────────────────────────────────────

  void _paintSun(Canvas canvas, Offset center, double radius, double time) {
    canvas.drawCircle(
      center,
      radius * 3.1,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            CorazonColors.goldLight.withValues(alpha: 0.42),
            CorazonColors.gold.withValues(alpha: 0.16),
            CorazonColors.orange.withValues(alpha: 0),
          ],
          stops: const <double>[0, 0.48, 1],
        ).createShader(Rect.fromCircle(center: center, radius: radius * 3.1)),
    );
    for (final factor in <double>[1.42, 1.85, 2.35]) {
      canvas.drawCircle(
        center,
        radius * factor,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.max(1.0, radius * 0.018)
          ..color = CorazonColors.gold.withValues(
            alpha: factor > 2 ? 0.1 : 0.18,
          ),
      );
    }

    // Rayos alternos, como los de un sol de feria.
    final rayPaint = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = math.max(2.0, radius * 0.05)
      ..color = CorazonColors.gold.withValues(alpha: 0.24);
    final rayRotation = time * 0.045;
    for (var i = 0; i < 20; i++) {
      final angle = rayRotation + i * math.pi * 2 / 20;
      final long = i.isEven;
      final inner = radius * 1.3;
      final breathe = 1 + 0.085 * math.sin(time * 0.65 + i * 0.7);
      final outer = radius * (long ? 1.72 : 1.52) * breathe;
      canvas.drawLine(
        center + Offset(math.cos(angle), math.sin(angle)) * inner,
        center + Offset(math.cos(angle), math.sin(angle)) * outer,
        rayPaint,
      );
    }

    final disc = Rect.fromCircle(center: center, radius: radius);
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.3, -0.34),
          radius: 1.05,
          colors: const <Color>[
            Color(0xFFFFFCEB),
            Color(0xFFFFE6A6),
            Color(0xFFF3BD60),
            Color(0xFFE7974B),
          ],
          stops: const <double>[0, 0.34, 0.72, 1],
        ).createShader(disc),
    );
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1.2, radius * 0.025)
        ..color = Colors.white.withValues(alpha: 0.45),
    );
  }

  void _paintCloud(Canvas canvas, Offset center, double unit, Color color) {
    final paint = Paint()..color = color;
    canvas.drawCircle(
      center + Offset(-unit * 0.7, unit * 0.12),
      unit * 0.46,
      paint,
    );
    canvas.drawCircle(
      center + Offset(-unit * 0.12, -unit * 0.18),
      unit * 0.62,
      paint,
    );
    canvas.drawCircle(
      center + Offset(unit * 0.55, unit * 0.08),
      unit * 0.5,
      paint,
    );
    canvas.drawCircle(
      center + Offset(unit * 1.02, unit * 0.24),
      unit * 0.32,
      paint,
    );
    final base = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: center + Offset(unit * 0.15, unit * 0.38),
        width: unit * 2.7,
        height: unit * 0.46,
      ),
      Radius.circular(unit * 0.23),
    );
    canvas.drawRRect(base, paint);
  }

  void _paintBird(
    Canvas canvas,
    Offset center,
    double size,
    Color color,
    double flap,
  ) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.1, size * 0.12)
      ..strokeCap = StrokeCap.round
      ..color = color;
    final lift = size * (0.35 + 0.25 * math.sin(flap * 3));
    final left = Path()
      ..moveTo(center.dx - size, center.dy - lift)
      ..quadraticBezierTo(
        center.dx - size * 0.45,
        center.dy - size * 0.05,
        center.dx,
        center.dy,
      );
    final right = Path()
      ..moveTo(center.dx + size, center.dy - lift)
      ..quadraticBezierTo(
        center.dx + size * 0.45,
        center.dy - size * 0.05,
        center.dx,
        center.dy,
      );
    canvas.drawPath(left, paint);
    canvas.drawPath(right, paint);
  }

  void _paintFerrisWheel(Canvas canvas, Offset center, double r, double time) {
    final structure = CorazonColors.greenDeep.withValues(alpha: 0.8);
    final baseY = center.dy + r * 1.5;
    final legPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = math.max(1.6, r * 0.075)
      ..color = structure;
    canvas.drawLine(
      center + Offset(0, r * 0.08),
      Offset(center.dx - r * 0.62, baseY),
      legPaint,
    );
    canvas.drawLine(
      center + Offset(0, r * 0.08),
      Offset(center.dx + r * 0.62, baseY),
      legPaint,
    );
    canvas.drawLine(
      Offset(center.dx - r * 0.86, baseY),
      Offset(center.dx + r * 0.86, baseY),
      Paint()
        ..strokeWidth = math.max(1.2, r * 0.05)
        ..strokeCap = StrokeCap.round
        ..color = structure,
    );

    canvas.drawCircle(
      center,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1.4, r * 0.065)
        ..color = structure,
    );
    canvas.drawCircle(
      center,
      r * 0.78,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1.0, r * 0.035)
        ..color = structure.withValues(alpha: 0.55),
    );

    const cabinColors = <Color>[
      CorazonColors.red,
      CorazonColors.gold,
      CorazonColors.green,
      CorazonColors.river,
      CorazonColors.orange,
      CorazonColors.cream,
    ];
    final rotation = time * 0.55;
    for (var i = 0; i < 12; i++) {
      final angle = rotation + i * math.pi * 2 / 12;
      final direction = Offset(math.cos(angle), math.sin(angle));
      canvas.drawLine(
        center,
        center + direction * r,
        Paint()
          ..strokeWidth = math.max(0.9, r * 0.035)
          ..color = structure.withValues(alpha: 0.55),
      );
      final rimPoint = center + direction * (r * 1.03);
      final cabinCenter = rimPoint + Offset(0, r * 0.18);
      canvas.drawLine(
        rimPoint,
        cabinCenter - Offset(0, r * 0.09),
        Paint()
          ..strokeWidth = math.max(0.8, r * 0.03)
          ..color = structure,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: cabinCenter,
            width: r * 0.23,
            height: r * 0.19,
          ),
          Radius.circular(r * 0.06),
        ),
        Paint()..color = cabinColors[i % cabinColors.length],
      );
      final blink = 0.45 + 0.55 * math.sin(time * 1.8 + i * 0.8).abs();
      canvas.drawCircle(
        rimPoint,
        math.max(1.0, r * 0.045),
        Paint()..color = CorazonColors.goldLight.withValues(alpha: 0.6 * blink),
      );
    }
    canvas.drawCircle(center, r * 0.12, Paint()..color = structure);
    canvas.drawCircle(center, r * 0.055, Paint()..color = CorazonColors.gold);
  }

  void _paintButterfly(
    Canvas canvas,
    Offset center,
    double size,
    Color color,
    double tilt,
    double time,
    double phase,
  ) {
    final flap = 0.35 + 0.65 * math.sin(time * 4.2 + phase * 2.3).abs();
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(tilt);
    canvas.save();
    canvas.scale(flap, 1);
    final wing = Paint()..color = color.withValues(alpha: 0.9);
    final light = Paint()..color = CorazonColors.cream.withValues(alpha: 0.38);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(-size * 0.55, -size * 0.2),
        width: size * 1.05,
        height: size * 1.1,
      ),
      wing,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size * 0.55, -size * 0.2),
        width: size * 1.05,
        height: size * 1.1,
      ),
      wing,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(-size * 0.38, size * 0.44),
        width: size * 0.75,
        height: size * 0.72,
      ),
      wing,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size * 0.38, size * 0.44),
        width: size * 0.75,
        height: size * 0.72,
      ),
      wing,
    );
    canvas.drawCircle(Offset(-size * 0.55, -size * 0.3), size * 0.22, light);
    canvas.drawCircle(Offset(size * 0.55, -size * 0.3), size * 0.22, light);
    canvas.restore();
    final bodyPaint = Paint()
      ..strokeWidth = math.max(1.0, size * 0.12)
      ..strokeCap = StrokeCap.round
      ..color = CorazonColors.inkSoft.withValues(alpha: 0.65);
    canvas.drawLine(Offset(0, -size * 0.55), Offset(0, size * 0.65), bodyPaint);
    final antennaPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(0.8, size * 0.07)
      ..strokeCap = StrokeCap.round
      ..color = CorazonColors.inkSoft.withValues(alpha: 0.5);
    canvas.drawLine(
      Offset(0, -size * 0.5),
      Offset(-size * 0.3, -size * 0.95),
      antennaPaint,
    );
    canvas.drawLine(
      Offset(0, -size * 0.5),
      Offset(size * 0.3, -size * 0.95),
      antennaPaint,
    );
    canvas.restore();
  }

  // ── Montañas ──────────────────────────────────────────────────────────

  Path _mountainPath(List<Offset> points, double w, double h) {
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 1; i < points.length; i++) {
      final previous = points[i - 1];
      final current = points[i];
      final mid = Offset((previous.dx + current.dx) / 2, current.dy);
      path.quadraticBezierTo(previous.dx, previous.dy, mid.dx, mid.dy);
    }
    path.lineTo(points.last.dx, h * 0.9);
    path.lineTo(-0.05 * w, h * 0.9);
    return path..close();
  }

  Path _hillPath(List<Offset> points, double w, double h) {
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 1; i < points.length - 1; i++) {
      final current = points[i];
      final next = points[i + 1];
      final mid = Offset(
        (current.dx + next.dx) / 2,
        (current.dy + next.dy) / 2,
      );
      path.quadraticBezierTo(current.dx, current.dy, mid.dx, mid.dy);
    }
    path.lineTo(points.last.dx, points.last.dy);
    path.lineTo(points.last.dx, h);
    path.lineTo(points.first.dx, h);
    return path..close();
  }

  void _paintSnowCap(
    Canvas canvas,
    Offset peak,
    double width,
    double w,
    double h,
  ) {
    final snow = Path()
      ..moveTo(peak.dx, peak.dy - width * 0.04)
      ..lineTo(peak.dx + width, peak.dy + width * 0.58)
      ..lineTo(peak.dx + width * 0.34, peak.dy + width * 0.42)
      ..lineTo(peak.dx + width * 0.08, peak.dy + width * 0.66)
      ..lineTo(peak.dx - width * 0.22, peak.dy + width * 0.4)
      ..lineTo(peak.dx - width * 0.56, peak.dy + width * 0.62)
      ..lineTo(peak.dx - width * 0.85, peak.dy + width * 0.48)
      ..close();
    canvas.drawPath(
      snow,
      Paint()..color = CorazonColors.white.withValues(alpha: 0.78),
    );
  }

  // ── Río ───────────────────────────────────────────────────────────────

  _RiverGeometry _paintRiver(Canvas canvas, Size size, double time) {
    final w = size.width;
    final h = size.height;
    final centerline = Path()
      ..moveTo(w * 0.5, h * 0.8)
      ..cubicTo(w * 0.56, h * 0.85, w * 0.3, h * 0.86, w * 0.38, h * 0.92)
      ..cubicTo(w * 0.44, h * 0.96, w * 0.27, h * 0.98, w * 0.32, h * 1.04);
    final metric = centerline.computeMetrics().first;

    const steps = 48;
    final spine = math.min(w, h * 0.9);
    final left = <Offset>[];
    final right = <Offset>[];
    for (var i = 0; i <= steps; i++) {
      final t = i / steps;
      final tangent = metric.getTangentForOffset(metric.length * t)!;
      final width =
          (spine * 0.006) +
          (spine * 0.05 - spine * 0.006) * math.pow(t, 1.6).toDouble();
      final normal = Offset(-tangent.vector.dy, tangent.vector.dx);
      left.add(tangent.position + normal * width);
      right.add(tangent.position - normal * width);
    }
    final river = Path()..moveTo(left.first.dx, left.first.dy);
    for (final point in left.skip(1)) {
      river.lineTo(point.dx, point.dy);
    }
    for (final point in right.reversed) {
      river.lineTo(point.dx, point.dy);
    }
    river.close();

    canvas.drawPath(
      river,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            Color(0xFFD9EEE8),
            Color(0xFFA6D7D5),
            Color(0xFF6BBCC2),
          ],
          stops: <double>[0, 0.45, 1],
        ).createShader(Rect.fromLTWH(0, h * 0.79, w, h * 0.25)),
    );
    // Orilla clara.
    canvas.drawPath(
      river,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1.2, w * 0.004)
        ..color = Colors.white.withValues(alpha: 0.32),
    );
    return _RiverGeometry(metric, steps, w, h);
  }

  void _paintRiverGlints(
    Canvas canvas,
    Size size,
    double time,
    _RiverGeometry river,
  ) {
    final w = size.width;
    final metric = river.metric;
    for (var i = 0; i < 9; i++) {
      final t = (animation.value * 1.25 + i * 0.113) % 1.0;
      final tangent = metric.getTangentForOffset(metric.length * t);
      if (tangent == null) continue;
      final spine = math.min(w, size.height * 0.9);
      final width = spine * (0.008 + 0.075 * math.pow(t, 1.6).toDouble());
      final normal = Offset(-tangent.vector.dy, tangent.vector.dx);
      final center =
          tangent.position + normal * (i.isEven ? width * 0.35 : -width * 0.25);
      final length = width * (0.25 + 0.2 * math.sin(time + i));
      final fade = math.sin(math.pi * t).clamp(0.0, 1.0).toDouble();
      canvas.drawLine(
        center - tangent.vector * length,
        center + tangent.vector * length,
        Paint()
          ..strokeCap = StrokeCap.round
          ..strokeWidth = math.max(1.4, w * 0.005)
          ..color = Colors.white.withValues(alpha: 0.48 * fade),
      );
    }
  }

  // ── Palmeras y follaje ───────────────────────────────────────────────

  void _paintPalm(
    Canvas canvas,
    Offset base,
    double height,
    double time,
    double phase,
    double lean,
    Color color,
  ) {
    final sway = math.sin(time * 0.55 + phase) * height * 0.025;
    final top = Offset(base.dx + lean * 4 + sway, base.dy - height);
    final trunk = Path()
      ..moveTo(base.dx, base.dy)
      ..quadraticBezierTo(
        base.dx + lean * 1.4,
        base.dy - height * 0.5,
        top.dx,
        top.dy,
      );
    canvas.drawPath(
      trunk,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(2.2, height * 0.04)
        ..strokeCap = StrokeCap.round
        ..color = color,
    );

    final frondPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(2.0, height * 0.035)
      ..strokeCap = StrokeCap.round
      ..color = color;
    for (var i = 0; i < 7; i++) {
      final angle =
          -math.pi + i * math.pi / 6 + math.sin(time * 0.5 + phase + i) * 0.035;
      final length = height * (0.34 + (i % 2) * 0.07);
      final tip =
          top +
          Offset(
            math.cos(angle) * length,
            math.sin(angle) * length * 0.62 + height * 0.06,
          );
      final control =
          top +
          Offset(
            math.cos(angle) * length * 0.55,
            math.sin(angle) * length * 0.22 - height * 0.1,
          );
      final frond = Path()
        ..moveTo(top.dx, top.dy)
        ..quadraticBezierTo(control.dx, control.dy, tip.dx, tip.dy);
      canvas.drawPath(frond, frondPaint);
      // Folíolos.
      for (var j = 1; j < 5; j++) {
        final f = j / 5;
        final point =
            top +
            Offset(
              (control.dx - top.dx) * 2 * f * (1 - f) +
                  (tip.dx - top.dx) * f * f,
              (control.dy - top.dy) * 2 * f * (1 - f) +
                  (tip.dy - top.dy) * f * f,
            );
        final side = Offset(
          math.sin(angle) * height * 0.03,
          height * 0.055 * (1 - f * 0.5),
        );
        canvas.drawLine(
          point - side * 0.4,
          point + side,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeCap = StrokeCap.round
            ..strokeWidth = math.max(1.2, height * 0.017)
            ..color = color,
        );
      }
    }
  }

  void _paintFoliage(
    Canvas canvas,
    Size size,
    double time, {
    required bool left,
  }) {
    final w = size.width;
    final h = size.height;
    final mirror = left ? 1.0 : -1.0;
    final originX = left ? -w * 0.03 : w * 1.03;
    final originY = h * 1.04;
    final sway = math.sin(time * 0.5 + (left ? 0.2 : 1.8)) * w * 0.006;

    final branchBase = Offset(originX, originY);
    final branchTip = Offset(
      originX + mirror * w * 0.17 + sway,
      originY - h * 0.14,
    );
    final branch = Path()
      ..moveTo(branchBase.dx, branchBase.dy)
      ..quadraticBezierTo(
        originX + mirror * w * 0.08,
        originY - h * 0.11,
        branchTip.dx,
        branchTip.dy,
      );
    canvas.drawPath(
      branch,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(2.0, w * 0.006)
        ..strokeCap = StrokeCap.round
        ..color = CorazonColors.greenDeep.withValues(alpha: 0.82),
    );

    final leafColors = <Color>[
      CorazonColors.greenDeep.withValues(alpha: 0.82),
      CorazonColors.green.withValues(alpha: 0.7),
      const Color(0xFF4A9574).withValues(alpha: 0.72),
    ];
    for (var i = 0; i < 5; i++) {
      final f = 0.18 + i * 0.17;
      final base = Offset(
        branchBase.dx + (branchTip.dx - branchBase.dx) * f,
        branchBase.dy +
            (branchTip.dy - branchBase.dy) * f -
            h * 0.035 * (1 - f) * 0.3,
      );
      final angle =
          -0.65 -
          i * 0.13 +
          (left ? 0.0 : math.pi) +
          math.sin(time * 0.5 + i) * 0.04;
      final length = w * (0.06 + (i % 3) * 0.008);
      final tip =
          base +
          Offset(
            math.cos(angle) * length,
            math.sin(angle) * length * (left ? 1 : -1),
          );
      canvas.drawPath(
        hojaPath(base, tip, length * 0.26),
        Paint()..color = leafColors[i % leafColors.length],
      );
      // Nervio central.
      canvas.drawLine(
        base,
        base + (tip - base) * 0.82,
        Paint()
          ..strokeWidth = math.max(0.9, w * 0.0025)
          ..strokeCap = StrokeCap.round
          ..color = CorazonColors.paperLight.withValues(alpha: 0.25),
      );
    }

    // Frutos: cerezas de café o mazorcas de cacao.
    final fruitCenter = Offset(
      branchBase.dx + (branchTip.dx - branchBase.dx) * 0.45,
      branchBase.dy + (branchTip.dy - branchBase.dy) * 0.45 + h * 0.028,
    );
    if (left) {
      for (var i = 0; i < 3; i++) {
        final center =
            fruitCenter + Offset(mirror * w * 0.014 * i, -h * 0.009 * i);
        canvas.drawCircle(
          center,
          w * 0.011,
          Paint()..color = CorazonColors.red,
        );
        canvas.drawCircle(
          center + Offset(-w * 0.003, -w * 0.003),
          w * 0.004,
          Paint()..color = CorazonColors.redDeep.withValues(alpha: 0.8),
        );
      }
    } else {
      final podBase = fruitCenter + Offset(mirror * w * 0.008, -h * 0.008);
      final podTip = fruitCenter + Offset(mirror * w * 0.048, h * 0.04);
      canvas.drawPath(
        hojaPath(podBase, podTip, w * 0.024),
        Paint()..color = CorazonColors.gold,
      );
      canvas.drawPath(
        hojaPath(podBase, podTip, w * 0.016),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.max(1, w * 0.003)
          ..color = CorazonColors.goldDeep.withValues(alpha: 0.7),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _VallePainter oldDelegate) =>
      oldDelegate.animation != animation;
}

class _RiverGeometry {
  const _RiverGeometry(this.metric, this.steps, this.width, this.height);

  final PathMetric metric;
  final int steps;
  final double width;
  final double height;
}
