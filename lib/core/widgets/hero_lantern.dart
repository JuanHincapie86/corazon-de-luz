import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../features/game/domain/entities/tile.dart';
import '../../features/game/presentation/widgets/tile_painter.dart';
import '../theme/app_colors.dart';

/// Ilustración principal de la portada: una luna-linterna rodeada de piezas
/// de circuito que flotan en órbita. Reutiliza el pintor real de las piezas
/// para que la portada y el tablero hablen el mismo idioma visual.
class HeroLantern extends StatefulWidget {
  const HeroLantern({
    super.key,
    required this.size,
    this.accent = LumenColors.aqua,
    this.motionEnabled = true,
  });

  final double size;
  final Color accent;
  final bool motionEnabled;

  @override
  State<HeroLantern> createState() => _HeroLanternState();
}

class _HeroLanternState extends State<HeroLantern>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 38),
      value: 0.14,
    );
    if (widget.motionEnabled) _controller.repeat();
  }

  @override
  void didUpdateWidget(covariant HeroLantern oldWidget) {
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
    return SizedBox.square(
      dimension: widget.size,
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _HeroLanternPainter(
            animation: _controller,
            accent: widget.accent,
          ),
          isComplex: true,
          willChange: widget.motionEnabled,
        ),
      ),
    );
  }
}

class _OrbitTile {
  const _OrbitTile({
    required this.type,
    required this.powered,
    required this.accent,
    required this.baseAngle,
    required this.phase,
  });

  final TileType type;
  final bool powered;
  final Color accent;
  final double baseAngle;
  final double phase;
}

class _HeroLanternPainter extends CustomPainter {
  _HeroLanternPainter({required this.animation, required this.accent})
    : super(repaint: animation);

  final Animation<double> animation;
  final Color accent;

  static const List<_OrbitTile> _tiles = <_OrbitTile>[
    _OrbitTile(
      type: TileType.straight,
      powered: true,
      accent: LumenColors.aqua,
      baseAngle: -2.45,
      phase: 0.0,
    ),
    _OrbitTile(
      type: TileType.elbow,
      powered: true,
      accent: LumenColors.iris,
      baseAngle: -0.65,
      phase: 1.4,
    ),
    _OrbitTile(
      type: TileType.tee,
      powered: true,
      accent: Color(0xFFFFB47D),
      baseAngle: 0.62,
      phase: 2.6,
    ),
    _OrbitTile(
      type: TileType.elbow,
      powered: false,
      accent: LumenColors.rose,
      baseAngle: 2.45,
      phase: 3.9,
    ),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    if (s <= 0) return;
    final center = Offset(size.width / 2, size.height / 2);
    final time = animation.value * math.pi * 2;

    _paintHalo(canvas, center, s * 0.54, <Color>[
      accent.withValues(alpha: 0.22),
      accent.withValues(alpha: 0.07),
      Colors.transparent,
    ]);
    _paintHalo(canvas, center + Offset(s * 0.06, -s * 0.12), s * 0.4, <Color>[
      LumenColors.gold.withValues(alpha: 0.17),
      LumenColors.gold.withValues(alpha: 0.04),
      Colors.transparent,
    ]);
    _paintHalo(canvas, center + Offset(-s * 0.2, s * 0.2), s * 0.32, <Color>[
      LumenColors.rose.withValues(alpha: 0.11),
      LumenColors.rose.withValues(alpha: 0),
    ]);

    // Anillos y arcos orbitales.
    final outerRing = s * 0.455;
    final tileOrbit = s * 0.405;
    final innerRing = s * 0.325;
    final thinLine = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.0032
      ..color = Colors.white.withValues(alpha: 0.065);
    canvas.drawCircle(center, outerRing, thinLine);
    canvas.drawCircle(
      center,
      innerRing,
      thinLine..color = Colors.white.withValues(alpha: 0.045),
    );
    canvas.drawCircle(
      center,
      tileOrbit,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.0032
        ..color = Colors.white.withValues(alpha: 0.075),
    );

    _paintArc(
      canvas,
      center,
      outerRing,
      -2.65 + math.sin(time * 0.4) * 0.08,
      0.95,
      accent.withValues(alpha: 0.45),
      s * 0.0075,
    );
    _paintArc(
      canvas,
      center,
      outerRing,
      0.55,
      0.6,
      LumenColors.iris.withValues(alpha: 0.34),
      s * 0.0065,
    );
    _paintArc(
      canvas,
      center,
      innerRing,
      2.4 + math.cos(time * 0.5) * 0.1,
      0.8,
      LumenColors.gold.withValues(alpha: 0.3),
      s * 0.0055,
    );

    // Polvo de estrellas dentro de la ilustración.
    final random = math.Random(904);
    for (var i = 0; i < 34; i++) {
      final x = (random.nextDouble() - 0.5) * s * 0.94;
      final y = (random.nextDouble() - 0.5) * s * 0.94;
      final radius = 0.5 + math.pow(random.nextDouble(), 2.2) * 1.4;
      final phase = random.nextDouble() * math.pi * 2;
      final twinkle =
          0.55 + 0.45 * math.sin(time * (0.7 + i % 3 * 0.4) + phase);
      final color = i % 7 == 0
          ? accent
          : i % 11 == 0
          ? LumenColors.gold
          : Colors.white;
      canvas.drawCircle(
        center + Offset(x, y),
        radius,
        Paint()
          ..color = color.withValues(
            alpha: (0.16 + 0.4 * (0.5 + 0.5 * twinkle))
                .clamp(0.0, 1.0)
                .toDouble(),
          ),
      );
    }

    // Piezas flotando alrededor de la luna.
    final tileSize = s * 0.15;
    for (final tile in _tiles) {
      final angle = tile.baseAngle + math.sin(time * 0.55 + tile.phase) * 0.115;
      final radius = tileOrbit + math.sin(time * 0.8 + tile.phase) * s * 0.011;
      final position =
          center + Offset(math.cos(angle), math.sin(angle)) * radius;
      final rock = math.sin(time * 0.6 + tile.phase) * 0.09;

      _paintHalo(canvas, position, tileSize * 0.85, <Color>[
        (tile.powered ? tile.accent : Colors.white).withValues(alpha: 0.17),
        Colors.transparent,
      ]);
      canvas.save();
      canvas.translate(position.dx - tileSize / 2, position.dy - tileSize / 2);
      canvas.rotate(rock);
      TilePainter(
        type: tile.type,
        powered: tile.powered,
        accent: tile.accent,
      ).paint(canvas, Size.square(tileSize));
      canvas.restore();
    }

    // Pequeño satélite en la órbita interior.
    final satelliteAngle = time * 0.5 - 0.6;
    final satellite =
        center +
        Offset(math.cos(satelliteAngle), math.sin(satelliteAngle)) * s * 0.265;
    final satelliteColor = accent;
    _paintHalo(canvas, satellite, s * 0.035, <Color>[
      satelliteColor.withValues(alpha: 0.42),
      satelliteColor.withValues(alpha: 0),
    ]);
    canvas.drawCircle(satellite, s * 0.011, Paint()..color = satelliteColor);
    canvas.drawCircle(
      satellite,
      s * 0.011,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.002
        ..color = Colors.white.withValues(alpha: 0.7),
    );

    // Luna-linterna central.
    final breathe = 1 + 0.04 * math.sin(time * 1.4);
    _paintHalo(canvas, center, s * 0.33 * breathe, <Color>[
      LumenColors.gold.withValues(alpha: 0.4),
      LumenColors.gold.withValues(alpha: 0.12),
      Colors.transparent,
    ]);

    final orbRadius = s * 0.155;
    final orbRect = Rect.fromCircle(center: center, radius: orbRadius);
    canvas.drawCircle(
      center,
      orbRadius,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.36, -0.4),
          radius: 1.02,
          colors: const <Color>[
            Color(0xFFFFFFFF),
            Color(0xFFFFF3CC),
            Color(0xFFFFD27F),
            Color(0xFFF19A57),
            Color(0xFFC4685B),
          ],
          stops: const <double>[0, 0.3, 0.62, 0.86, 1],
        ).createShader(orbRect),
    );

    // Cráteres suaves para convertir la esfera en una luna.
    final craterPaint = Paint();
    final craters = <({double x, double y, double r, double alpha})>[
      (x: -0.055, y: 0.045, r: 0.036, alpha: 0.15),
      (x: 0.05, y: 0.068, r: 0.024, alpha: 0.13),
      (x: 0.038, y: -0.042, r: 0.019, alpha: 0.11),
      (x: -0.082, y: -0.03, r: 0.013, alpha: 0.1),
    ];
    for (final crater in craters) {
      final craterCenter = center + Offset(crater.x * s, crater.y * s);
      canvas.drawCircle(
        craterCenter,
        crater.r * s,
        craterPaint
          ..color = const Color(0xFF9C554C).withValues(alpha: crater.alpha),
      );
      canvas.drawCircle(
        craterCenter + Offset(-crater.r * s * 0.18, -crater.r * s * 0.2),
        crater.r * s * 0.72,
        craterPaint
          ..color = const Color(0xFFFFE6B8)
              .withValues(alpha: crater.alpha * 0.6),
      );
    }

    canvas.drawCircle(
      center,
      orbRadius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.003
        ..color = Colors.white.withValues(alpha: 0.35),
    );

    // Destello especular.
    _paintSparkle(
      canvas,
      center + Offset(-s * 0.052, -s * 0.06),
      s * 0.024,
      Colors.white.withValues(alpha: 0.86),
    );

    // Chispas exteriores con parpadeo lento.
    final sparkles =
        <({double x, double y, double r, double phase, Color color})>[
          (x: -0.45, y: -0.3, r: 0.027, phase: 0.2, color: LumenColors.gold),
          (x: 0.44, y: -0.36, r: 0.02, phase: 1.7, color: accent),
          (x: -0.4, y: 0.39, r: 0.018, phase: 2.9, color: Colors.white),
          (x: 0.42, y: 0.36, r: 0.024, phase: 4.1, color: LumenColors.iris),
        ];
    for (final sparkle in sparkles) {
      final pulse = 0.65 + 0.35 * math.sin(time * 0.9 + sparkle.phase);
      _paintSparkle(
        canvas,
        center + Offset(sparkle.x * s, sparkle.y * s),
        s * sparkle.r * (0.85 + 0.2 * pulse),
        sparkle.color.withValues(
          alpha: (0.55 + 0.4 * pulse).clamp(0.0, 1.0).toDouble(),
        ),
      );
    }
  }

  void _paintHalo(
    Canvas canvas,
    Offset center,
    double radius,
    List<Color> colors,
  ) {
    if (radius <= 0) return;
    final stops = colors.length == 2
        ? const <double>[0, 1]
        : const <double>[0, 0.5, 1];
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = RadialGradient(
          colors: colors,
          stops: stops,
        ).createShader(Rect.fromCircle(center: center, radius: radius)),
    );
  }

  void _paintArc(
    Canvas canvas,
    Offset center,
    double radius,
    double startAngle,
    double sweepAngle,
    Color color,
    double strokeWidth,
  ) {
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round
        ..color = color,
    );
  }

  void _paintSparkle(Canvas canvas, Offset center, double radius, Color color) {
    if (radius <= 0) return;
    final inner = radius * 0.2;
    final path = Path();
    for (var i = 0; i < 8; i++) {
      final r = i.isEven ? radius : inner;
      final angle = -math.pi / 2 + i * math.pi / 4;
      final point = center + Offset(math.cos(angle), math.sin(angle)) * r;
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    path.close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _HeroLanternPainter oldDelegate) =>
      oldDelegate.accent != accent || oldDelegate.animation != animation;
}
