import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Fondo vivo de Lumen: nebulosas, estrellas titilantes, luciérnagas y una
/// estrella fugaz ocasional. Se dibuja una sola vez por ruta y permanece
/// detrás de toda la navegación para dar continuidad a la experiencia.
class AuroraBackground extends StatefulWidget {
  const AuroraBackground({super.key, this.motionEnabled = true});

  final bool motionEnabled;

  @override
  State<AuroraBackground> createState() => _AuroraBackgroundState();
}

class _AuroraBackgroundState extends State<AuroraBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 46),
      value: 0.18,
    );
    if (widget.motionEnabled) _controller.repeat();
  }

  @override
  void didUpdateWidget(covariant AuroraBackground oldWidget) {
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
        painter: _AuroraPainter(_controller),
        isComplex: true,
        willChange: widget.motionEnabled,
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _Star {
  const _Star({
    required this.x,
    required this.y,
    required this.radius,
    required this.opacity,
    required this.phase,
    required this.twinkleSpeed,
    required this.color,
    required this.isBright,
  });

  final double x;
  final double y;
  final double radius;
  final double opacity;
  final double phase;
  final double twinkleSpeed;
  final Color color;
  final bool isBright;
}

class _Firefly {
  const _Firefly({
    required this.x,
    required this.y,
    required this.driftX,
    required this.driftY,
    required this.speed,
    required this.phase,
    required this.size,
    required this.color,
  });

  final double x;
  final double y;
  final double driftX;
  final double driftY;
  final double speed;
  final double phase;
  final double size;
  final Color color;
}

class _AuroraPainter extends CustomPainter {
  _AuroraPainter(this.animation) : super(repaint: animation);

  final Animation<double> animation;

  static const List<Color> _baseColors = <Color>[
    LumenColors.night,
    Color(0xFF090F2D),
    Color(0xFF13113B),
    Color(0xFF1B1245),
    Color(0xFF0A0D24),
  ];

  static final List<_Star> _stars = _buildStars();
  static final List<_Firefly> _fireflies = _buildFireflies();

  static const List<List<Offset>> _constellations = <List<Offset>>[
    <Offset>[
      Offset(0.69, 0.11),
      Offset(0.765, 0.165),
      Offset(0.845, 0.12),
      Offset(0.91, 0.215),
      Offset(0.82, 0.265),
      Offset(0.74, 0.225),
      Offset(0.69, 0.11),
    ],
    <Offset>[
      Offset(0.065, 0.70),
      Offset(0.14, 0.755),
      Offset(0.225, 0.72),
      Offset(0.19, 0.84),
    ],
  ];

  static List<_Star> _buildStars() {
    final random = math.Random(20260214);
    const brightColors = <Color>[
      Colors.white,
      LumenColors.aqua,
      LumenColors.iris,
      LumenColors.gold,
      Colors.white,
    ];
    return List<_Star>.generate(128, (index) {
      final bright = index < 11;
      return _Star(
        x: random.nextDouble(),
        y: random.nextDouble(),
        radius: bright
            ? 1.25 + random.nextDouble() * 1.2
            : 0.3 + math.pow(random.nextDouble(), 2.2) * 1.15,
        opacity: bright
            ? 0.65 + random.nextDouble() * 0.3
            : 0.22 + random.nextDouble() * 0.5,
        phase: random.nextDouble() * math.pi * 2,
        twinkleSpeed: random.nextBool() ? 0.5 + random.nextDouble() * 1.4 : 0,
        color: bright
            ? brightColors[random.nextInt(brightColors.length)]
            : Colors.white,
        isBright: bright,
      );
    });
  }

  static List<_Firefly> _buildFireflies() {
    final random = math.Random(117);
    const colors = <Color>[
      LumenColors.aqua,
      LumenColors.gold,
      LumenColors.iris,
      LumenColors.rose,
    ];
    return List<_Firefly>.generate(9, (index) {
      return _Firefly(
        x: 0.08 + random.nextDouble() * 0.84,
        y: 0.1 + random.nextDouble() * 0.8,
        driftX: 0.012 + random.nextDouble() * 0.025,
        driftY: 0.018 + random.nextDouble() * 0.03,
        speed: 0.35 + random.nextDouble() * 0.55,
        phase: random.nextDouble() * math.pi * 2,
        size: 2.2 + random.nextDouble() * 2.6,
        color: colors[index % colors.length],
      );
    });
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final rect = Offset.zero & size;
    final phase = animation.value;
    final time = phase * math.pi * 2;
    final shortestSide = size.shortestSide;
    final starScale = (shortestSide / 420).clamp(0.85, 2.2).toDouble();
    final diagonal = size.longestSide;

    // 1. Cielo base.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: _baseColors,
          stops: <double>[0, 0.27, 0.55, 0.79, 1],
        ).createShader(rect),
    );

    // 2. Nebulosas de color que respiran muy despacio.
    _paintGlow(
      canvas,
      Offset(
        size.width * (0.13 + 0.035 * math.sin(time)),
        size.height * (0.17 + 0.025 * math.cos(time * 0.8)),
      ),
      diagonal * 0.55,
      LumenColors.aqua,
      0.20,
    );
    _paintGlow(
      canvas,
      Offset(
        size.width * (0.87 - 0.03 * math.cos(time * 0.9)),
        size.height * (0.64 + 0.03 * math.sin(time * 0.7)),
      ),
      diagonal * 0.62,
      LumenColors.iris,
      0.24,
    );
    _paintGlow(
      canvas,
      Offset(
        size.width * (0.28 + 0.02 * math.sin(time * 0.6 + 1.3)),
        size.height * (0.95 + 0.02 * math.cos(time * 0.5)),
      ),
      diagonal * 0.42,
      Color(0xFFD6539A),
      0.16,
    );
    _paintGlow(
      canvas,
      Offset(size.width * 0.74, size.height * 0.02),
      diagonal * 0.3,
      LumenColors.gold,
      0.08,
    );

    // 3. Constelaciones finas.
    final linePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.075)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9 * starScale
      ..strokeCap = StrokeCap.round;
    for (final constellation in _constellations) {
      final path = Path();
      for (var i = 0; i < constellation.length; i++) {
        final point = Offset(
          constellation[i].dx * size.width,
          constellation[i].dy * size.height,
        );
        if (i == 0) {
          path.moveTo(point.dx, point.dy);
        } else {
          path.lineTo(point.dx, point.dy);
        }
      }
      canvas.drawPath(path, linePaint);
      for (final node in constellation) {
        final center = Offset(node.dx * size.width, node.dy * size.height);
        canvas.drawCircle(
          center,
          2.1 * starScale,
          Paint()..color = Colors.white.withValues(alpha: 0.82),
        );
        canvas.drawCircle(
          center,
          6.5 * starScale,
          Paint()..color = LumenColors.aqua.withValues(alpha: 0.08),
        );
      }
    }

    // 4. Estrellas.
    for (final star in _stars) {
      final center = Offset(star.x * size.width, star.y * size.height);
      final twinkle = star.twinkleSpeed == 0
          ? 1.0
          : 0.62 + 0.38 * math.sin(time * star.twinkleSpeed + star.phase);
      final alpha = (star.opacity * (0.65 + 0.35 * twinkle))
          .clamp(0.0, 1.0)
          .toDouble();
      final color = star.color.withValues(alpha: alpha);
      final radius = star.radius * starScale;

      if (star.isBright) {
        canvas.drawCircle(
          center,
          radius * 4.4,
          Paint()
            ..shader =
                RadialGradient(
                  colors: <Color>[
                    color.withValues(alpha: alpha * 0.28),
                    color.withValues(alpha: 0),
                  ],
                ).createShader(
                  Rect.fromCircle(center: center, radius: radius * 4.4),
                ),
        );
        final flarePaint = Paint()
          ..color = color.withValues(alpha: alpha * 0.75)
          ..strokeWidth = radius * 0.42
          ..strokeCap = StrokeCap.round;
        final flare = radius * 3.4;
        canvas.drawLine(
          Offset(center.dx - flare, center.dy),
          Offset(center.dx + flare, center.dy),
          flarePaint,
        );
        canvas.drawLine(
          Offset(center.dx, center.dy - flare),
          Offset(center.dx, center.dy + flare),
          flarePaint,
        );
      }

      canvas.drawCircle(center, radius, Paint()..color = color);
    }

    // 5. Luciérnagas a la deriva.
    for (final firefly in _fireflies) {
      final x =
          firefly.x +
          firefly.driftX * math.sin(time * firefly.speed + firefly.phase);
      final y =
          firefly.y +
          firefly.driftY * math.cos(time * firefly.speed * 0.8 + firefly.phase);
      final center = Offset(x * size.width, y * size.height);
      final pulse =
          0.62 + 0.38 * math.sin(time * firefly.speed * 2.1 + firefly.phase);
      final radius = firefly.size * starScale;
      final color = firefly.color.withValues(
        alpha: (0.72 * pulse).clamp(0.0, 1.0).toDouble(),
      );

      canvas.drawCircle(
        center,
        radius * 5.5,
        Paint()
          ..shader = RadialGradient(
            colors: <Color>[
              firefly.color.withValues(alpha: 0.32 * pulse),
              firefly.color.withValues(alpha: 0.08 * pulse),
              firefly.color.withValues(alpha: 0),
            ],
            stops: const <double>[0, 0.45, 1],
          ).createShader(Rect.fromCircle(center: center, radius: radius * 5.5)),
      );
      canvas.drawCircle(center, radius, Paint()..color = color);
    }

    // 6. Estrella fugaz: un destello breve una vez por ciclo.
    final elapsed = phase * 46;
    final shooting = (elapsed - 16.5) / 2.1;
    if (shooting > 0 && shooting < 1) {
      _paintShootingStar(canvas, size, shooting);
    }

    // 7. Viñeta para dar profundidad y concentrar la atención en el centro.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          radius: 1.05,
          colors: <Color>[
            Colors.transparent,
            LumenColors.night.withValues(alpha: 0.18),
            LumenColors.night.withValues(alpha: 0.64),
          ],
          stops: const <double>[0.42, 0.78, 1],
        ).createShader(rect),
    );
  }

  void _paintGlow(
    Canvas canvas,
    Offset center,
    double radius,
    Color color,
    double intensity,
  ) {
    final paint = Paint()
      ..shader = RadialGradient(
        colors: <Color>[
          color.withValues(alpha: intensity),
          color.withValues(alpha: intensity * 0.38),
          color.withValues(alpha: 0),
        ],
        stops: const <double>[0, 0.46, 1],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, paint);
  }

  void _paintShootingStar(Canvas canvas, Size size, double progress) {
    final fade = math.sin(progress * math.pi).clamp(0.0, 1.0).toDouble();
    final start = Offset(size.width * 0.16, size.height * 0.12);
    final travel = Offset(size.width * 0.34, size.height * 0.19);
    final head = start + travel * progress;
    final direction = travel / travel.distance;
    final tailLength = size.shortestSide * 0.26;
    final tail = head - direction * tailLength;

    final paint = Paint()
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..shader = LinearGradient(
        colors: <Color>[
          Colors.white.withValues(alpha: 0),
          LumenColors.aqua.withValues(alpha: 0.35 * fade),
          Colors.white.withValues(alpha: 0.92 * fade),
        ],
        stops: const <double>[0, 0.7, 1],
      ).createShader(Rect.fromPoints(tail, head));
    canvas.drawLine(tail, head, paint);
    canvas.drawCircle(
      head,
      5.0,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            Colors.white.withValues(alpha: 0.85 * fade),
            LumenColors.aqua.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: head, radius: 5.0)),
    );
  }

  @override
  bool shouldRepaint(covariant _AuroraPainter oldDelegate) =>
      oldDelegate.animation != animation;
}
