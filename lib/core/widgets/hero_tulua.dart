import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../features/game/domain/entities/tile.dart';
import '../../features/game/presentation/widgets/tile_painter.dart';
import '../theme/app_colors.dart';
import '../theme/brand_shapes.dart';

/// Ilustración principal de «Corazón de Luz»: una ventana en arco con la
/// Tuluá del Valle —corazón-sol, cordillera, pueblo, río, puente y palmas—
/// escoltada por baldozas de luz, banderines y ramas de café y cacao.
class HeroTulua extends StatefulWidget {
  const HeroTulua({
    super.key,
    required this.size,
    this.accent = CorazonColors.orange,
    this.motionEnabled = true,
  });

  final double size;
  final Color accent;
  final bool motionEnabled;

  @override
  State<HeroTulua> createState() => _HeroTuluaState();
}

class _HeroTuluaState extends State<HeroTulua>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 40),
      value: 0.12,
    );
    if (widget.motionEnabled) _controller.repeat();
  }

  @override
  void didUpdateWidget(covariant HeroTulua oldWidget) {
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
          painter: _HeroTuluaPainter(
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

class _HeroTileSpec {
  const _HeroTileSpec({
    required this.x,
    required this.y,
    required this.size,
    required this.type,
    required this.powered,
    required this.color,
    required this.phase,
  });

  final double x;
  final double y;
  final double size;
  final TileType type;
  final bool powered;
  final Color color;
  final double phase;
}

class _HeroTuluaPainter extends CustomPainter {
  _HeroTuluaPainter({required this.animation, required this.accent})
    : super(repaint: animation);

  final Animation<double> animation;
  final Color accent;

  static const List<_HeroTileSpec> _tiles = <_HeroTileSpec>[
    _HeroTileSpec(
      x: 0.075,
      y: 0.35,
      size: 0.145,
      type: TileType.elbow,
      powered: true,
      color: CorazonColors.river,
      phase: 0.3,
    ),
    _HeroTileSpec(
      x: 0.915,
      y: 0.31,
      size: 0.13,
      type: TileType.straight,
      powered: true,
      color: CorazonColors.orange,
      phase: 1.8,
    ),
    _HeroTileSpec(
      x: 0.92,
      y: 0.66,
      size: 0.14,
      type: TileType.tee,
      powered: false,
      color: CorazonColors.gold,
      phase: 3.2,
    ),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    if (s <= 0) return;
    final center = Offset(size.width / 2, size.height / 2);
    final time = animation.value * math.pi * 2;
    final arch = _archPath(s);

    // Halo de papel cálido detrás de la postal.
    canvas.drawCircle(
      center + Offset(0, s * 0.02),
      s * 0.54,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            CorazonColors.goldLight.withValues(alpha: 0.42),
            CorazonColors.orange.withValues(alpha: 0.12),
            CorazonColors.orange.withValues(alpha: 0),
          ],
          stops: const <double>[0, 0.56, 1],
        ).createShader(Rect.fromCircle(center: center, radius: s * 0.54)),
    );

    // Sombra de la ventana.
    canvas.save();
    canvas.translate(0, s * 0.018);
    canvas.drawPath(
      arch,
      Paint()
        ..color = CorazonColors.cocoa.withValues(alpha: 0.25)
        ..maskFilter = ui.MaskFilter.blur(ui.BlurStyle.normal, s * 0.022),
    );
    canvas.restore();

    // Escena interior recortada por el arco.
    canvas.save();
    canvas.clipPath(arch);
    _paintScene(canvas, s, time);
    canvas.restore();

    // Marco de la ventana.
    canvas.drawPath(
      arch,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.036
        ..strokeJoin = StrokeJoin.round
        ..color = CorazonColors.greenDeep,
    );
    canvas.drawPath(
      arch,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.021
        ..strokeJoin = StrokeJoin.round
        ..color = CorazonColors.paperLight,
    );
    canvas.drawPath(
      arch,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.007
        ..strokeJoin = StrokeJoin.round
        ..color = CorazonColors.gold,
    );

    // Banderines de feria sobre la ventana.
    _paintBunting(canvas, s, time);

    // Baldozas de luz flotando a los lados.
    for (final tile in _tiles) {
      final bob = math.sin(time * 0.7 + tile.phase) * s * 0.011;
      final tileSize = s * tile.size;
      final position = Offset(s * tile.x, s * tile.y + bob);
      canvas.drawCircle(
        position,
        tileSize * 0.8,
        Paint()
          ..shader =
              RadialGradient(
                colors: <Color>[
                  (tile.powered ? tile.color : CorazonColors.gold).withValues(
                    alpha: 0.22,
                  ),
                  Colors.transparent,
                ],
              ).createShader(
                Rect.fromCircle(center: position, radius: tileSize * 0.8),
              ),
      );
      canvas.save();
      canvas.translate(position.dx - tileSize / 2, position.dy - tileSize / 2);
      canvas.rotate(math.sin(time * 0.55 + tile.phase) * 0.085);
      TilePainter(
        type: tile.type,
        powered: tile.powered,
        accent: tile.color,
      ).paint(canvas, Size.square(tileSize));
      canvas.restore();
    }

    // Ramas de café y cacao escoltando la base.
    _paintCornerBranch(canvas, s, time, left: true);
    _paintCornerBranch(canvas, s, time, left: false);

    // Chispas de papel.
    final sparkles =
        <({double x, double y, double r, double phase, Color color})>[
          (x: 0.09, y: 0.58, r: 0.02, phase: 0.4, color: CorazonColors.gold),
          (x: 0.86, y: 0.48, r: 0.016, phase: 2.1, color: CorazonColors.red),
          (x: 0.11, y: 0.2, r: 0.014, phase: 3.4, color: CorazonColors.green),
          (x: 0.78, y: 0.83, r: 0.019, phase: 4.7, color: accent),
          (x: 0.26, y: 0.065, r: 0.013, phase: 1.3, color: CorazonColors.gold),
          (x: 0.74, y: 0.075, r: 0.012, phase: 5.3, color: CorazonColors.river),
        ];
    for (final sparkle in sparkles) {
      final pulse = 0.65 + 0.35 * math.sin(time * 0.9 + sparkle.phase);
      canvas.drawPath(
        destelloPath(
          Offset(s * sparkle.x, s * sparkle.y),
          s * sparkle.r * (0.85 + 0.2 * pulse),
        ),
        Paint()
          ..color = sparkle.color.withValues(
            alpha: (0.58 + 0.38 * pulse).clamp(0.0, 1.0).toDouble(),
          ),
      );
    }

    // Placa con el nombre de la ciudad.
    _paintPlaque(canvas, s);
  }

  // ── Geometría base ───────────────────────────────────────────────────

  Path _archPath(double s) {
    final left = s * 0.18;
    final right = s * 0.82;
    final top = s * 0.165;
    final bottom = s * 0.865;
    final radius = (right - left) / 2;
    final arcCenterY = top + radius;
    final corner = s * 0.035;
    final path = Path()
      ..moveTo(left, bottom - corner)
      ..lineTo(left, arcCenterY)
      ..arcTo(
        Rect.fromCircle(center: Offset(s * 0.5, arcCenterY), radius: radius),
        math.pi,
        math.pi,
        false,
      )
      ..lineTo(right, bottom - corner)
      ..quadraticBezierTo(right, bottom, right - corner, bottom)
      ..lineTo(left + corner, bottom)
      ..quadraticBezierTo(left, bottom, left, bottom - corner);
    return path..close();
  }

  // ── Escena interior ──────────────────────────────────────────────────

  void _paintScene(Canvas canvas, double s, double time) {
    final rect = Rect.fromLTWH(0, 0, s, s);

    // Cielo.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            Color(0xFFFBEBCF),
            Color(0xFFF8D5A6),
            Color(0xFFF2B27F),
            Color(0xFFEC9A6B),
          ],
          stops: <double>[0, 0.36, 0.68, 1],
        ).createShader(rect),
    );

    // Corazón-sol.
    _paintHeartSun(canvas, Offset(s * 0.5, s * 0.385), s, time);

    // Nubes.
    _paintCloud(
      canvas,
      Offset(s * 0.3 + math.sin(time * 0.2) * s * 0.012, s * 0.31),
      s * 0.036,
      const Color(0xFFFFF5E4).withValues(alpha: 0.72),
    );
    _paintCloud(
      canvas,
      Offset(s * 0.71 + math.sin(time * 0.17 + 1.7) * s * 0.01, s * 0.45),
      s * 0.03,
      const Color(0xFFFFEFDB).withValues(alpha: 0.6),
    );
    _paintCloud(
      canvas,
      Offset(s * 0.38 + math.sin(time * 0.23 + 3) * s * 0.01, s * 0.5),
      s * 0.022,
      const Color(0xFFFFF2E0).withValues(alpha: 0.5),
    );

    // Pájaros.
    for (var i = 0; i < 3; i++) {
      final bx = s * (0.3 + i * 0.085) + math.sin(time * 0.25 + i) * s * 0.02;
      final by =
          s * (0.31 + (i.isEven ? 0.0 : 0.035)) +
          math.cos(time * 0.3 + i) * s * 0.008;
      _paintBird(
        canvas,
        Offset(bx, by),
        s * 0.011,
        CorazonColors.inkSoft.withValues(alpha: 0.36),
        time + i,
      );
    }

    // Cordillera.
    final farRidge = <Offset>[
      Offset(s * 0.14, s * 0.635),
      Offset(s * 0.235, s * 0.575),
      Offset(s * 0.3, s * 0.615),
      Offset(s * 0.385, s * 0.54),
      Offset(s * 0.47, s * 0.605),
      Offset(s * 0.565, s * 0.555),
      Offset(s * 0.665, s * 0.62),
      Offset(s * 0.75, s * 0.585),
      Offset(s * 0.86, s * 0.63),
    ];
    final farPath = _ridgePath(farRidge, s);
    canvas.drawPath(
      farPath,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xFF9EBDA6), Color(0xFFC0BFA0)],
        ).createShader(Rect.fromLTWH(0, s * 0.52, s, s * 0.38)),
    );
    _paintSnow(canvas, Offset(s * 0.385, s * 0.54), s * 0.026);
    _paintSnow(canvas, Offset(s * 0.565, s * 0.555), s * 0.021);
    _paintSnow(canvas, Offset(s * 0.235, s * 0.575), s * 0.018);

    // Colinas.
    final middle = <Offset>[
      Offset(s * 0.14, s * 0.695),
      Offset(s * 0.3, s * 0.665),
      Offset(s * 0.47, s * 0.685),
      Offset(s * 0.62, s * 0.66),
      Offset(s * 0.86, s * 0.69),
    ];
    canvas.drawPath(
      _hillsPath(middle, s),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xFF6FA080), Color(0xFF4D8468)],
        ).createShader(Rect.fromLTWH(0, s * 0.64, s, s * 0.36)),
    );

    final near = <Offset>[
      Offset(s * 0.14, s * 0.77),
      Offset(s * 0.35, s * 0.735),
      Offset(s * 0.55, s * 0.76),
      Offset(s * 0.74, s * 0.74),
      Offset(s * 0.86, s * 0.76),
    ];
    canvas.drawPath(
      _hillsPath(near, s),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xFF44805F), Color(0xFF2F644D)],
        ).createShader(Rect.fromLTWH(0, s * 0.72, s, s * 0.28)),
    );

    // Rueda de feria al fondo, entre las colinas y el pueblo.
    _paintFerrisWheel(canvas, Offset(s * 0.73, s * 0.672), s * 0.048, time);
    _paintFloatingBalloons(canvas, s, time);

    // Río Tuluá con puente.
    _paintRiver(canvas, s, time);
    _paintBridge(canvas, s);

    // Pueblo con iglesia de dos torres y casas de tejado terracota.
    _paintTown(canvas, s, time);

    // Suelo y palmas cercanas.
    final ground = Path()
      ..moveTo(0, s * 0.865)
      ..quadraticBezierTo(s * 0.3, s * 0.835, s * 0.52, s * 0.865)
      ..quadraticBezierTo(s * 0.76, s * 0.89, s, s * 0.85)
      ..lineTo(s, s)
      ..lineTo(0, s)
      ..close();
    canvas.drawPath(
      ground,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xFF2E634D), Color(0xFF1B4537)],
        ).createShader(Rect.fromLTWH(0, s * 0.82, s, s * 0.2)),
    );

    _paintPalm(
      canvas,
      s,
      Offset(s * 0.29, s * 0.885),
      s * 0.16,
      time,
      0.4,
      0.65,
    );
    _paintPalm(
      canvas,
      s,
      Offset(s * 0.75, s * 0.875),
      s * 0.145,
      time,
      2.1,
      -0.55,
    );

    _paintForeground(canvas, s, time);

    // Banderines interiores.
    _paintBuntingInside(canvas, s, time);

    // Mariposas que revolotean frente a la postal.
    _paintButterfly(
      canvas,
      Offset(
        s * (0.66 + 0.055 * math.sin(time * 0.75 + 0.4)),
        s * (0.46 + 0.032 * math.sin(time * 1.15 + 1.1)),
      ),
      s * 0.016,
      CorazonColors.gold,
      0.25 + math.sin(time * 1.4) * 0.2,
      time,
      0.4,
    );
    _paintButterfly(
      canvas,
      Offset(
        s * (0.3 + 0.062 * math.sin(time * 0.68 + 1.8)),
        s * (0.59 + 0.028 * math.cos(time * 0.95 + 0.5)),
      ),
      s * 0.013,
      CorazonColors.river,
      -0.2 + math.cos(time * 1.2) * 0.2,
      time,
      1.8,
    );
    _paintButterfly(
      canvas,
      Offset(
        s * (0.36 + 0.05 * math.cos(time * 0.8 + 2.4)),
        s * (0.27 + 0.03 * math.sin(time * 1.05 + 0.2)),
      ),
      s * 0.011,
      const Color(0xFFFFF4DF),
      -0.15 + math.sin(time * 1.7) * 0.18,
      time,
      2.8,
    );
  }

  void _paintHeartSun(Canvas canvas, Offset center, double s, double time) {
    final pulse = 1 + 0.035 * math.sin(time * 1.5);
    final outer = s * 0.265 * pulse;
    canvas.drawCircle(
      center,
      outer,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            CorazonColors.goldLight.withValues(alpha: 0.55),
            CorazonColors.orange.withValues(alpha: 0.2),
            Colors.transparent,
          ],
          stops: const <double>[0, 0.48, 1],
        ).createShader(Rect.fromCircle(center: center, radius: outer)),
    );

    // Rayos que giran lentamente.
    final rayPaint = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = s * 0.011
      ..color = CorazonColors.gold.withValues(alpha: 0.55);
    for (var i = 0; i < 16; i++) {
      final angle = time * 0.08 + i * math.pi * 2 / 16;
      final long = i.isEven;
      final inner = s * (long ? 0.15 : 0.14) * pulse;
      final outerRay = s * (long ? 0.195 : 0.172) * pulse;
      canvas.drawLine(
        center + Offset(math.cos(angle), math.sin(angle)) * inner,
        center + Offset(math.cos(angle), math.sin(angle)) * outerRay,
        rayPaint,
      );
    }

    // Corazón rojo.
    final heart = corazonHeartPath(
      center + Offset(0, s * 0.008),
      s * 0.175 * pulse,
    );
    canvas.drawPath(
      heart,
      Paint()
        ..color = CorazonColors.red.withValues(alpha: 0.5)
        ..maskFilter = ui.MaskFilter.blur(ui.BlurStyle.normal, s * 0.022),
    );
    canvas.drawPath(
      heart,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: const <Color>[
            Color(0xFFF06A52),
            Color(0xFFC8403A),
            Color(0xFF942A2A),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: s * 0.11)),
    );
    canvas.drawPath(
      heart,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.006
        ..color = CorazonColors.cream.withValues(alpha: 0.45),
    );

    // Núcleo de luz.
    final core = center + Offset(0, s * 0.012);
    canvas.drawCircle(
      core,
      s * 0.062,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            Colors.white.withValues(alpha: 0.95),
            CorazonColors.goldLight.withValues(alpha: 0.75),
            CorazonColors.gold.withValues(alpha: 0),
          ],
          stops: const <double>[0, 0.45, 1],
        ).createShader(Rect.fromCircle(center: core, radius: s * 0.062)),
    );
    canvas.drawPath(
      destelloPath(core, s * 0.047 * (0.94 + 0.06 * math.sin(time * 2))),
      Paint()..color = const Color(0xFFFFF8E0),
    );
  }

  void _paintCloud(Canvas canvas, Offset center, double unit, Color color) {
    final paint = Paint()..color = color;
    canvas.drawCircle(
      center + Offset(-unit * 0.7, unit * 0.14),
      unit * 0.46,
      paint,
    );
    canvas.drawCircle(
      center + Offset(-unit * 0.1, -unit * 0.2),
      unit * 0.62,
      paint,
    );
    canvas.drawCircle(
      center + Offset(unit * 0.55, unit * 0.08),
      unit * 0.48,
      paint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: center + Offset(unit * 0.1, unit * 0.38),
          width: unit * 2.55,
          height: unit * 0.44,
        ),
        Radius.circular(unit * 0.22),
      ),
      paint,
    );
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
      ..strokeWidth = math.max(1.0, size * 0.15)
      ..strokeCap = StrokeCap.round
      ..color = color;
    final lift = size * (0.3 + 0.25 * math.sin(flap * 3));
    canvas.drawPath(
      Path()
        ..moveTo(center.dx - size, center.dy - lift)
        ..quadraticBezierTo(
          center.dx - size * 0.4,
          center.dy,
          center.dx,
          center.dy,
        ),
      paint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(center.dx + size, center.dy - lift)
        ..quadraticBezierTo(
          center.dx + size * 0.4,
          center.dy,
          center.dx,
          center.dy,
        ),
      paint,
    );
  }

  Path _ridgePath(List<Offset> points, double s) {
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 1; i < points.length; i++) {
      final previous = points[i - 1];
      final current = points[i];
      final mid = Offset((previous.dx + current.dx) / 2, current.dy);
      path.quadraticBezierTo(previous.dx, previous.dy, mid.dx, mid.dy);
    }
    path
      ..lineTo(points.last.dx, s * 0.9)
      ..lineTo(points.first.dx, s * 0.9)
      ..close();
    return path;
  }

  Path _hillsPath(List<Offset> points, double s) {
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
    path
      ..lineTo(points.last.dx, points.last.dy)
      ..lineTo(points.last.dx, s)
      ..lineTo(points.first.dx, s)
      ..close();
    return path;
  }

  void _paintSnow(Canvas canvas, Offset peak, double width) {
    final snow = Path()
      ..moveTo(peak.dx, peak.dy - width * 0.04)
      ..lineTo(peak.dx + width, peak.dy + width * 0.6)
      ..lineTo(peak.dx + width * 0.34, peak.dy + width * 0.42)
      ..lineTo(peak.dx + width * 0.08, peak.dy + width * 0.66)
      ..lineTo(peak.dx - width * 0.24, peak.dy + width * 0.4)
      ..lineTo(peak.dx - width * 0.58, peak.dy + width * 0.6)
      ..lineTo(peak.dx - width * 0.86, peak.dy + width * 0.46)
      ..close();
    canvas.drawPath(
      snow,
      Paint()..color = CorazonColors.white.withValues(alpha: 0.82),
    );
  }

  void _paintRiver(Canvas canvas, double s, double time) {
    final centerline = Path()
      ..moveTo(s * 0.48, s * 0.69)
      ..cubicTo(s * 0.55, s * 0.735, s * 0.32, s * 0.755, s * 0.4, s * 0.805)
      ..cubicTo(s * 0.47, s * 0.85, s * 0.27, s * 0.875, s * 0.35, s * 0.93);
    final metric = centerline.computeMetrics().first;
    const steps = 28;
    final left = <Offset>[];
    final right = <Offset>[];
    for (var i = 0; i <= steps; i++) {
      final t = i / steps;
      final tangent = metric.getTangentForOffset(metric.length * t)!;
      final width = s * (0.012 + 0.058 * math.pow(t, 1.5).toDouble());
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
            Color(0xFFC2E5DB),
            Color(0xFF6AC0C2),
            Color(0xFF2A93A3),
          ],
          stops: <double>[0, 0.45, 1],
        ).createShader(Rect.fromLTWH(0, s * 0.68, s, s * 0.26)),
    );
    canvas.drawPath(
      river,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.003
        ..color = Colors.white.withValues(alpha: 0.36),
    );

    // Brillos del agua.
    for (var i = 0; i < 6; i++) {
      final t = (animation.value * 1.3 + i * 0.17) % 1.0;
      final tangent = metric.getTangentForOffset(metric.length * t);
      if (tangent == null) continue;
      final width = s * (0.008 + 0.03 * math.pow(t, 1.5).toDouble());
      final normal = Offset(-tangent.vector.dy, tangent.vector.dx);
      final center =
          tangent.position +
          normal * (i.isEven ? width * 0.3 : -width * 0.25) +
          Offset(0, -s * 0.03 * t);
      final fade = math.sin(math.pi * t).clamp(0.0, 1.0).toDouble();
      final length = width * (0.28 + 0.16 * math.sin(time + i));
      canvas.drawLine(
        center - tangent.vector * length,
        center + tangent.vector * length,
        Paint()
          ..strokeCap = StrokeCap.round
          ..strokeWidth = s * 0.004
          ..color = Colors.white.withValues(alpha: 0.58 * fade),
      );
    }

    // Barquito de papel que baja por el río Tuluá.
    final boatT = (animation.value * 1.55 + 0.18) % 1.0;
    if (boatT > 0.06 && boatT < 0.94) {
      final tangent = metric.getTangentForOffset(metric.length * boatT);
      if (tangent != null) {
        final fade = math
            .min((boatT - 0.06) / 0.1, (0.94 - boatT) / 0.1)
            .clamp(0.0, 1.0)
            .toDouble();
        final normal = Offset(-tangent.vector.dy, tangent.vector.dx);
        final boatCenter =
            tangent.position + normal * (s * 0.016) + Offset(0, -s * 0.006);
        _paintPaperBoat(
          canvas,
          boatCenter,
          math.atan2(tangent.vector.dy, tangent.vector.dx),
          s * 0.034,
          fade,
          time,
        );
      }
    }
  }

  void _paintPaperBoat(
    Canvas canvas,
    Offset center,
    double angle,
    double size,
    double fade,
    double time,
  ) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(angle);
    final bob = math.sin(time * 2.2) * size * 0.04;
    canvas.translate(0, bob);

    // Estela y ondas.
    final ripplePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(0.8, size * 0.06)
      ..strokeCap = StrokeCap.round
      ..color = Colors.white.withValues(alpha: 0.35 * fade);
    canvas.drawLine(
      Offset(size * 0.45, size * 0.22),
      Offset(size * 1.15, size * 0.18),
      ripplePaint,
    );
    canvas.drawLine(
      Offset(-size * 0.95, size * 0.26),
      Offset(-size * 0.55, size * 0.23),
      ripplePaint,
    );

    // Casco.
    final hull = Path()
      ..moveTo(-size * 1.05, -size * 0.16)
      ..lineTo(size * 1.05, -size * 0.16)
      ..lineTo(size * 0.62, size * 0.28)
      ..lineTo(-size * 0.62, size * 0.28)
      ..close();
    canvas.drawPath(
      hull,
      Paint()..color = CorazonColors.white.withValues(alpha: 0.94 * fade),
    );
    canvas.drawLine(
      Offset(-size, -size * 0.12),
      Offset(size, -size * 0.12),
      Paint()
        ..strokeWidth = math.max(0.7, size * 0.055)
        ..color = CorazonColors.river.withValues(alpha: 0.5 * fade),
    );
    // Vela triangular de papel.
    final sail = Path()
      ..moveTo(0, -size * 0.16)
      ..lineTo(size * 0.08, -size * 1.02)
      ..lineTo(size * 0.66, -size * 0.16)
      ..close();
    canvas.drawPath(
      sail,
      Paint()..color = CorazonColors.cream.withValues(alpha: 0.96 * fade),
    );
    canvas.drawLine(
      Offset(0.04 * size, -size * 0.98),
      Offset(0.04 * size, -size * 0.16),
      Paint()
        ..strokeWidth = math.max(0.8, size * 0.055)
        ..color = CorazonColors.riverDeep.withValues(alpha: 0.45 * fade),
    );
    // Bandera pequeña tricolor.
    canvas.drawLine(
      Offset(0.05 * size, -size * 0.98),
      Offset(0.05 * size, -size * 1.22),
      Paint()
        ..strokeWidth = math.max(0.7, size * 0.045)
        ..color = CorazonColors.inkSoft.withValues(alpha: 0.55 * fade),
    );
    final flag = Path()
      ..moveTo(0.05 * size, -size * 1.22)
      ..lineTo(size * 0.38, -size * 1.12)
      ..lineTo(0.05 * size, -size * 1.0)
      ..close();
    canvas.drawPath(
      flag,
      Paint()..color = CorazonColors.red.withValues(alpha: 0.92 * fade),
    );
    canvas.restore();
  }

  void _paintFerrisWheel(Canvas canvas, Offset center, double r, double time) {
    final structure = CorazonColors.greenDeep.withValues(alpha: 0.86);
    final baseY = center.dy + r * 1.52;
    final legPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = math.max(1.2, r * 0.08)
      ..color = structure;
    canvas.drawLine(
      center + Offset(0, r * 0.08),
      Offset(center.dx - r * 0.64, baseY),
      legPaint,
    );
    canvas.drawLine(
      center + Offset(0, r * 0.08),
      Offset(center.dx + r * 0.64, baseY),
      legPaint,
    );
    canvas.drawLine(
      Offset(center.dx - r * 0.86, baseY),
      Offset(center.dx + r * 0.86, baseY),
      Paint()
        ..strokeWidth = math.max(0.9, r * 0.055)
        ..strokeCap = StrokeCap.round
        ..color = structure,
    );
    canvas.drawCircle(
      center,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1.2, r * 0.07)
        ..color = structure,
    );
    canvas.drawCircle(
      center,
      r * 0.78,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(0.8, r * 0.04)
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
    final rotation = time * 0.6;
    for (var i = 0; i < 10; i++) {
      final angle = rotation + i * math.pi * 2 / 10;
      final direction = Offset(math.cos(angle), math.sin(angle));
      canvas.drawLine(
        center,
        center + direction * r,
        Paint()
          ..strokeWidth = math.max(0.7, r * 0.04)
          ..color = structure.withValues(alpha: 0.55),
      );
      final rimPoint = center + direction * (r * 1.03);
      final cabinCenter = rimPoint + Offset(0, r * 0.2);
      canvas.drawLine(
        rimPoint,
        cabinCenter - Offset(0, r * 0.1),
        Paint()
          ..strokeWidth = math.max(0.7, r * 0.035)
          ..color = structure,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: cabinCenter,
            width: r * 0.26,
            height: r * 0.22,
          ),
          Radius.circular(r * 0.07),
        ),
        Paint()..color = cabinColors[i % cabinColors.length],
      );
      final blink = 0.5 + 0.5 * math.sin(time * 1.9 + i * 0.75).abs();
      canvas.drawCircle(
        rimPoint,
        math.max(0.8, r * 0.05),
        Paint()
          ..color = CorazonColors.goldLight.withValues(alpha: 0.82 * blink),
      );
    }
    canvas.drawCircle(center, r * 0.14, Paint()..color = structure);
    canvas.drawCircle(center, r * 0.065, Paint()..color = CorazonColors.gold);
  }

  void _paintFloatingBalloons(Canvas canvas, double s, double time) {
    const balloons =
        <({double x, double speed, double phase, double size, Color color})>[
          (
            x: 0.29,
            speed: 0.3,
            phase: 0.12,
            size: 0.036,
            color: CorazonColors.red,
          ),
          (
            x: 0.68,
            speed: 0.25,
            phase: 0.52,
            size: 0.032,
            color: CorazonColors.gold,
          ),
          (
            x: 0.79,
            speed: 0.28,
            phase: 0.8,
            size: 0.029,
            color: CorazonColors.river,
          ),
        ];
    for (final balloon in balloons) {
      final progress = (animation.value * balloon.speed + balloon.phase) % 1.0;
      final fade = math
          .min(1.0, math.min(progress / 0.08, (1 - progress) / 0.12))
          .clamp(0.0, 1.0)
          .toDouble();
      if (fade <= 0) continue;
      final center = Offset(
        s * balloon.x + math.sin(time * 0.8 + balloon.phase * 7) * s * 0.012,
        s * 0.8 - progress * s * 0.6,
      );
      _paintBalloon(
        canvas,
        center,
        s * balloon.size,
        balloon.color,
        time,
        balloon.phase,
        fade,
      );
    }
  }

  void _paintBalloon(
    Canvas canvas,
    Offset center,
    double size,
    Color color,
    double time,
    double phase,
    double fade,
  ) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(math.sin(time * 1.1 + phase * 8) * 0.12);
    final alpha = fade.clamp(0.0, 1.0).toDouble();
    canvas.drawPath(
      Path()
        ..moveTo(0, size * 1.28)
        ..quadraticBezierTo(size * 0.3, size * 1.9, -size * 0.08, size * 2.5),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(0.8, size * 0.06)
        ..strokeCap = StrokeCap.round
        ..color = CorazonColors.inkSoft.withValues(alpha: 0.35 * alpha),
    );
    final envelope = Rect.fromCenter(
      center: Offset.zero,
      width: size * 2.1,
      height: size * 2.6,
    );
    canvas.drawOval(
      envelope,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.36, -0.42),
          radius: 1.1,
          colors: <Color>[
            ValleAccents.lighten(color, 0.38).withValues(alpha: alpha),
            color.withValues(alpha: alpha),
            ValleAccents.darken(color, 0.18).withValues(alpha: alpha),
          ],
          stops: const <double>[0, 0.58, 1],
        ).createShader(envelope),
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset.zero,
        width: size * 0.68,
        height: size * 2.56,
      ),
      Paint()..color = CorazonColors.cream.withValues(alpha: 0.32 * alpha),
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(-size * 0.46, -size * 0.56),
        width: size * 0.42,
        height: size * 0.72,
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.42 * alpha),
    );
    canvas.drawPath(
      Path()
        ..moveTo(0, size * 1.24)
        ..lineTo(-size * 0.19, size * 1.46)
        ..lineTo(size * 0.19, size * 1.46)
        ..close(),
      Paint()..color = ValleAccents.darken(color, 0.1).withValues(alpha: alpha),
    );
    canvas.restore();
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
    final flap = 0.32 + 0.68 * math.sin(time * 4.4 + phase * 2.2).abs();
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(tilt);
    canvas.save();
    canvas.scale(flap, 1);
    final wing = Paint()..color = color.withValues(alpha: 0.94);
    final light = Paint()..color = CorazonColors.white.withValues(alpha: 0.42);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(-size * 0.55, -size * 0.22),
        width: size * 1.02,
        height: size * 1.08,
      ),
      wing,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size * 0.55, -size * 0.22),
        width: size * 1.02,
        height: size * 1.08,
      ),
      wing,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(-size * 0.38, size * 0.44),
        width: size * 0.72,
        height: size * 0.7,
      ),
      wing,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size * 0.38, size * 0.44),
        width: size * 0.72,
        height: size * 0.7,
      ),
      wing,
    );
    canvas.drawCircle(Offset(-size * 0.55, -size * 0.32), size * 0.22, light);
    canvas.drawCircle(Offset(size * 0.55, -size * 0.32), size * 0.22, light);
    canvas.restore();
    final bodyPaint = Paint()
      ..strokeWidth = math.max(0.8, size * 0.13)
      ..strokeCap = StrokeCap.round
      ..color = CorazonColors.inkSoft.withValues(alpha: 0.7);
    canvas.drawLine(Offset(0, -size * 0.55), Offset(0, size * 0.66), bodyPaint);
    final antennaPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(0.6, size * 0.075)
      ..strokeCap = StrokeCap.round
      ..color = CorazonColors.inkSoft.withValues(alpha: 0.55);
    canvas.drawLine(
      Offset(0, -size * 0.5),
      Offset(-size * 0.32, -size * 0.98),
      antennaPaint,
    );
    canvas.drawLine(
      Offset(0, -size * 0.5),
      Offset(size * 0.32, -size * 0.98),
      antennaPaint,
    );
    canvas.restore();
  }

  void _paintBridge(Canvas canvas, double s) {
    final left = s * 0.345;
    final right = s * 0.47;
    final y = s * 0.805;
    final stone = const Color(0xFFFFF0D5);
    final stoneDark = const Color(0xFFD2B48A);
    final deck = Path()
      ..moveTo(left, y)
      ..quadraticBezierTo((left + right) / 2, y - s * 0.022, right, y);
    canvas.drawPath(
      deck,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.014
        ..strokeCap = StrokeCap.round
        ..color = stone,
    );
    canvas.drawPath(
      deck,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.004
        ..strokeCap = StrokeCap.round
        ..color = stoneDark,
    );
    // Arco y pilares.
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset((left + right) / 2, y + s * 0.012),
        width: (right - left) * 0.62,
        height: s * 0.05,
      ),
      math.pi,
      math.pi,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.008
        ..color = stone,
    );
    for (final f in <double>[0.06, 0.3, 0.7, 0.94]) {
      final px = left + (right - left) * f;
      final py = y - math.sin(f * math.pi) * s * 0.011;
      canvas.drawLine(
        Offset(px, py),
        Offset(px, py - s * 0.028),
        Paint()
          ..strokeWidth = s * 0.007
          ..strokeCap = StrokeCap.round
          ..color = stone,
      );
    }
  }

  void _paintTown(Canvas canvas, double s, double time) {
    final baseY = s * 0.77;
    const wall = Color(0xFFFFF1D6);
    const wallWarm = Color(0xFFF7DFB9);
    const roof = Color(0xFFC66645);
    const roofDark = Color(0xFF9D4D37);
    const outline = Color(0xFF5B4033);
    final outlinePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(0.8, s * 0.0025)
      ..color = outline.withValues(alpha: 0.4);

    // Casas a la izquierda.
    void house(double x, double width, double height, {Color tint = wall}) {
      final rect = Rect.fromLTWH(x, baseY - height, width, height);
      canvas.drawRect(rect, Paint()..color = tint);
      canvas.drawRect(rect, outlinePaint);
      final roofPath = Path()
        ..moveTo(x - width * 0.08, baseY - height)
        ..lineTo(x + width * 0.5, baseY - height - height * 0.48)
        ..lineTo(x + width * 1.08, baseY - height)
        ..close();
      canvas.drawPath(roofPath, Paint()..color = roof);
      canvas.drawPath(
        roofPath,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.max(0.7, s * 0.002)
          ..color = roofDark.withValues(alpha: 0.65),
      );
      // Ventana.
      final window = Rect.fromCenter(
        center: Offset(x + width * 0.5, baseY - height * 0.48),
        width: width * 0.2,
        height: height * 0.26,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(window, Radius.circular(s * 0.004)),
        Paint()..color = const Color(0xFFF5C15F),
      );
    }

    house(s * 0.475, s * 0.038, s * 0.044);
    house(s * 0.514, s * 0.04, s * 0.052, tint: wallWarm);
    house(s * 0.686, s * 0.04, s * 0.045);
    house(s * 0.728, s * 0.036, s * 0.04, tint: wallWarm);

    // Iglesia de dos torres.
    final churchLeft = s * 0.572;
    final churchRight = s * 0.672;
    final towerWidth = s * 0.026;
    // Nave central.
    canvas.drawRect(
      Rect.fromLTRB(
        churchLeft + towerWidth,
        baseY - s * 0.06,
        churchRight - towerWidth,
        baseY,
      ),
      Paint()..color = wall,
    );
    canvas.drawRect(
      Rect.fromLTRB(
        churchLeft + towerWidth,
        baseY - s * 0.06,
        churchRight - towerWidth,
        baseY,
      ),
      outlinePaint,
    );
    final naveRoof = Path()
      ..moveTo(churchLeft + towerWidth, baseY - s * 0.06)
      ..lineTo((churchLeft + churchRight) / 2, baseY - s * 0.09)
      ..lineTo(churchRight - towerWidth, baseY - s * 0.06)
      ..close();
    canvas.drawPath(naveRoof, Paint()..color = roof);
    // Ventanal y puerta.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset((churchLeft + churchRight) / 2, baseY - s * 0.032),
          width: s * 0.012,
          height: s * 0.026,
        ),
        Radius.circular(s * 0.005),
      ),
      Paint()..color = const Color(0xFFF5C15F),
    );
    // Torres.
    for (final x in <double>[churchLeft, churchRight - towerWidth]) {
      final towerRect = Rect.fromLTWH(
        x,
        baseY - s * 0.098,
        towerWidth,
        s * 0.098,
      );
      canvas.drawRect(towerRect, Paint()..color = wall);
      canvas.drawRect(towerRect, outlinePaint);
      final spire = Path()
        ..moveTo(x - s * 0.004, baseY - s * 0.098)
        ..lineTo(x + towerWidth / 2, baseY - s * 0.128)
        ..lineTo(x + towerWidth + s * 0.004, baseY - s * 0.098)
        ..close();
      canvas.drawPath(spire, Paint()..color = roofDark);
      // Cruz.
      final crossX = x + towerWidth / 2;
      final crossTop = baseY - s * 0.141;
      final crossBottom = baseY - s * 0.124;
      final crossPaint = Paint()
        ..strokeWidth = math.max(0.9, s * 0.003)
        ..strokeCap = StrokeCap.round
        ..color = CorazonColors.greenDeep;
      canvas.drawLine(
        Offset(crossX, crossTop),
        Offset(crossX, crossBottom),
        crossPaint,
      );
      canvas.drawLine(
        Offset(crossX - s * 0.005, crossTop + s * 0.006),
        Offset(crossX + s * 0.005, crossTop + s * 0.006),
        crossPaint,
      );
      // Campanario: vano oscuro con campana dorada que se mece.
      final belfry = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(crossX, baseY - s * 0.063),
          width: s * 0.01,
          height: s * 0.02,
        ),
        Radius.circular(s * 0.005),
      );
      canvas.drawRRect(belfry, Paint()..color = const Color(0xFF5B4033));
      canvas.save();
      canvas.translate(crossX, baseY - s * 0.072);
      canvas.rotate(math.sin(time * 1.65 + (x - churchLeft) * 55) * 0.26);
      final bell = Path()
        ..moveTo(0, 0)
        ..quadraticBezierTo(-s * 0.004, s * 0.002, -s * 0.005, s * 0.008)
        ..lineTo(-s * 0.008, s * 0.012)
        ..lineTo(s * 0.008, s * 0.012)
        ..lineTo(s * 0.005, s * 0.008)
        ..quadraticBezierTo(s * 0.004, s * 0.002, 0, 0)
        ..close();
      canvas.drawPath(bell, Paint()..color = const Color(0xFFF5C15F));
      canvas.drawCircle(
        Offset(0, s * 0.014),
        s * 0.0024,
        Paint()..color = CorazonColors.goldDeep,
      );
      canvas.restore();
    }

    // Cipreses junto al pueblo.
    for (final x in <double>[s * 0.552, s * 0.685, s * 0.772]) {
      canvas.drawLine(
        Offset(x, baseY + s * 0.01),
        Offset(x, baseY - s * 0.03),
        Paint()
          ..strokeWidth = s * 0.012
          ..strokeCap = StrokeCap.round
          ..color = const Color(0xFF2F6A50),
      );
    }
  }

  void _paintPalm(
    Canvas canvas,
    double s,
    Offset base,
    double height,
    double time,
    double phase,
    double lean,
  ) {
    final sway = math.sin(time * 0.55 + phase) * height * 0.03;
    final top = Offset(base.dx + lean * height * 0.25 + sway, base.dy - height);
    final trunkPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = math.max(1.8, height * 0.045)
      ..color = const Color(0xFF7B5338);
    canvas.drawPath(
      Path()
        ..moveTo(base.dx, base.dy)
        ..quadraticBezierTo(
          base.dx + lean * height * 0.1,
          base.dy - height * 0.55,
          top.dx,
          top.dy,
        ),
      trunkPaint,
    );
    final leafPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = math.max(1.6, height * 0.04)
      ..color = const Color(0xFF1F5B45);
    for (var i = 0; i < 7; i++) {
      final angle =
          -math.pi + i * math.pi / 6 + math.sin(time * 0.5 + phase + i) * 0.035;
      final length = height * (0.36 + (i % 2) * 0.06);
      final tip =
          top +
          Offset(
            math.cos(angle) * length,
            math.sin(angle) * length * 0.58 + height * 0.05,
          );
      final control =
          top +
          Offset(
            math.cos(angle) * length * 0.55,
            math.sin(angle) * length * 0.2 - height * 0.1,
          );
      canvas.drawPath(
        Path()
          ..moveTo(top.dx, top.dy)
          ..quadraticBezierTo(control.dx, control.dy, tip.dx, tip.dy),
        leafPaint,
      );
    }
  }

  void _paintForeground(Canvas canvas, double s, double time) {
    final leafColors = <Color>[
      const Color(0xFF1F5140),
      const Color(0xFF2F7558),
      const Color(0xFF3F8B68),
    ];
    for (var side = 0; side < 2; side++) {
      final left = side == 0;
      final mirror = left ? 1.0 : -1.0;
      final origin = Offset(left ? s * 0.16 : s * 0.84, s * 0.9);
      final sway = math.sin(time * 0.5 + side * 1.4) * s * 0.006;
      for (var i = 0; i < 4; i++) {
        final base = origin + Offset(mirror * s * 0.01 * i, -s * 0.004 * i);
        final angle = left ? -0.25 - i * 0.18 : math.pi + 0.25 + i * 0.18;
        final tip =
            base +
            Offset(
              math.cos(angle) * s * 0.085 + sway,
              math.sin(angle) * s * 0.07,
            );
        canvas.drawPath(
          hojaPath(base, tip, s * 0.024),
          Paint()
            ..color = leafColors[i % leafColors.length].withValues(alpha: 0.92),
        );
      }
    }
  }

  // ── Banderines ───────────────────────────────────────────────────────

  Offset _quadratic(Offset a, Offset control, Offset b, double t) {
    final u = 1 - t;
    return Offset(
      u * u * a.dx + 2 * u * t * control.dx + t * t * b.dx,
      u * u * a.dy + 2 * u * t * control.dy + t * t * b.dy,
    );
  }

  void _paintBunting(Canvas canvas, double s, double time) {
    final start = Offset(s * 0.115, s * 0.055);
    final end = Offset(s * 0.885, s * 0.055);
    final control = Offset(s * 0.5, s * 0.175);
    final stringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.0, s * 0.0035)
      ..color = CorazonColors.inkSoft.withValues(alpha: 0.45);
    canvas.drawPath(
      Path()
        ..moveTo(start.dx, start.dy)
        ..quadraticBezierTo(control.dx, control.dy, end.dx, end.dy),
      stringPaint,
    );
    final colors = <Color>[
      CorazonColors.red,
      CorazonColors.green,
      CorazonColors.white,
      CorazonColors.gold,
    ];
    for (var i = 0; i < 9; i++) {
      final t = 0.1 + i * 0.1;
      final point = _quadratic(start, control, end, t);
      final sway = math.sin(time * 0.9 + i * 0.8) * s * 0.004;
      final flagColor = colors[i % colors.length];
      final path = Path()
        ..moveTo(point.dx - s * 0.021, point.dy)
        ..lineTo(point.dx + s * 0.021, point.dy)
        ..lineTo(point.dx + sway, point.dy + s * 0.044)
        ..close();
      canvas.drawPath(path, Paint()..color = flagColor);
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.max(0.7, s * 0.002)
          ..color = CorazonColors.ink.withValues(alpha: 0.2),
      );
    }
  }

  void _paintBuntingInside(Canvas canvas, double s, double time) {
    final start = Offset(s * 0.2, s * 0.245);
    final end = Offset(s * 0.8, s * 0.245);
    final control = Offset(s * 0.5, s * 0.305);
    final stringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(0.8, s * 0.0022)
      ..color = CorazonColors.inkSoft.withValues(alpha: 0.3);
    canvas.drawPath(
      Path()
        ..moveTo(start.dx, start.dy)
        ..quadraticBezierTo(control.dx, control.dy, end.dx, end.dy),
      stringPaint,
    );
    final colors = <Color>[
      CorazonColors.red,
      CorazonColors.green,
      CorazonColors.white,
      CorazonColors.gold,
    ];
    for (var i = 0; i < 8; i++) {
      final t = 0.08 + i * 0.12;
      final point = _quadratic(start, control, end, t);
      final sway = math.sin(time * 0.85 + i * 0.7) * s * 0.003;
      final flagColor = colors[(i + 1) % colors.length];
      canvas.drawPath(
        Path()
          ..moveTo(point.dx - s * 0.014, point.dy)
          ..lineTo(point.dx + s * 0.014, point.dy)
          ..lineTo(point.dx + sway, point.dy + s * 0.03)
          ..close(),
        Paint()..color = flagColor,
      );
    }
  }

  // ── Placa y ramas exteriores ─────────────────────────────────────────

  void _paintPlaque(Canvas canvas, double s) {
    final center = Offset(s * 0.5, s * 0.918);
    final width = s * 0.355;
    final height = s * 0.088;
    final body = RRect.fromRectAndRadius(
      Rect.fromCenter(center: center, width: width, height: height),
      Radius.circular(s * 0.02),
    );
    // Colas del listón.
    for (final side in <double>[-1, 1]) {
      final x = center.dx + side * (width / 2 - s * 0.012);
      final tail = Path()
        ..moveTo(x, center.dy - height * 0.32)
        ..lineTo(x + side * s * 0.035, center.dy - height * 0.24)
        ..lineTo(x + side * s * 0.022, center.dy)
        ..lineTo(x + side * s * 0.035, center.dy + height * 0.24)
        ..lineTo(x, center.dy + height * 0.32)
        ..close();
      canvas.drawPath(tail, Paint()..color = CorazonColors.red);
      canvas.drawPath(
        tail,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.max(0.8, s * 0.002)
          ..color = CorazonColors.redDeep.withValues(alpha: 0.5),
      );
    }
    canvas.drawRRect(
      body.shift(Offset(0, s * 0.007)),
      Paint()
        ..color = CorazonColors.cocoa.withValues(alpha: 0.22)
        ..maskFilter = ui.MaskFilter.blur(ui.BlurStyle.normal, s * 0.01),
    );
    canvas.drawRRect(
      body,
      Paint()
        ..shader =
            const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: <Color>[Color(0xFF245F4B), Color(0xFF123B30)],
            ).createShader(
              Rect.fromCenter(center: center, width: width, height: height),
            ),
    );
    canvas.drawRRect(
      body.deflate(s * 0.006),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1.0, s * 0.0036)
        ..color = CorazonColors.gold,
    );

    // Franja tricolor dentro de la placa.
    final stripeY = center.dy - height * 0.27;
    final stripeW = width * 0.26;
    final stripeRect = Rect.fromLTWH(
      center.dx - stripeW / 2,
      stripeY,
      stripeW,
      height * 0.055,
    );
    final stripeColors = <Color>[
      CorazonColors.red,
      CorazonColors.green,
      CorazonColors.paperLight,
    ];
    for (var i = 0; i < 3; i++) {
      canvas.drawRect(
        Rect.fromLTWH(
          stripeRect.left + stripeW / 3 * i,
          stripeRect.top,
          stripeW / 3,
          stripeRect.height,
        ),
        Paint()..color = stripeColors[i],
      );
    }

    final titlePainter = TextPainter(
      text: TextSpan(
        text: 'TULUÁ',
        style: TextStyle(
          fontFamily: 'Caprasimo',
          fontSize: s * 0.041,
          letterSpacing: s * 0.006,
          height: 1.0,
          color: CorazonColors.cream,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    titlePainter.paint(
      canvas,
      Offset(center.dx - titlePainter.width / 2, stripeRect.bottom + s * 0.002),
    );
    final subtitlePainter = TextPainter(
      text: TextSpan(
        text: 'VALLE DEL CAUCA',
        style: TextStyle(
          fontFamily: 'Manrope',
          fontWeight: FontWeight.w800,
          fontSize: s * 0.0122,
          letterSpacing: s * 0.0024,
          height: 1.0,
          color: CorazonColors.goldLight,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    subtitlePainter.paint(
      canvas,
      Offset(center.dx - subtitlePainter.width / 2, center.dy + height * 0.27),
    );
  }

  void _paintCornerBranch(
    Canvas canvas,
    double s,
    double time, {
    required bool left,
  }) {
    final mirror = left ? 1.0 : -1.0;
    final origin = Offset(left ? s * 0.035 : s * 0.965, s * 0.88);
    final sway = math.sin(time * 0.5 + (left ? 0.3 : 1.6)) * s * 0.006;
    final tip = origin + Offset(mirror * s * 0.11 + sway, -s * 0.13);
    canvas.drawPath(
      Path()
        ..moveTo(origin.dx, origin.dy)
        ..quadraticBezierTo(
          origin.dx + mirror * s * 0.04,
          origin.dy - s * 0.085,
          tip.dx,
          tip.dy,
        ),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = math.max(1.8, s * 0.006)
        ..color = CorazonColors.greenDeep.withValues(alpha: 0.85),
    );
    final colors = <Color>[
      CorazonColors.greenDeep,
      CorazonColors.green,
      const Color(0xFF4C9B74),
    ];
    for (var i = 0; i < 5; i++) {
      final f = 0.18 + i * 0.17;
      final base = Offset(
        origin.dx + (tip.dx - origin.dx) * f,
        origin.dy + (tip.dy - origin.dy) * f,
      );
      final angle = left ? -0.7 - i * 0.12 : math.pi + 0.7 + i * 0.12;
      final length = s * (0.052 + (i % 2) * 0.012);
      final leafTip =
          base +
          Offset(
            math.cos(angle) * length,
            math.sin(angle) * length * (left ? 1 : -1),
          );
      final leaf = hojaPath(base, leafTip, length * 0.24);
      canvas.drawPath(leaf, Paint()..color = colors[i % colors.length]);
      canvas.drawLine(
        base,
        base + (leafTip - base) * 0.8,
        Paint()
          ..strokeWidth = math.max(0.7, s * 0.0018)
          ..color = CorazonColors.paperLight.withValues(alpha: 0.28),
      );
    }
    if (left) {
      final berry = origin + Offset(s * 0.055, -s * 0.055);
      for (var i = 0; i < 2; i++) {
        canvas.drawCircle(
          berry + Offset(s * 0.009 * i, -s * 0.006 * i),
          s * 0.0085,
          Paint()..color = CorazonColors.red,
        );
      }
    } else {
      final podBase = origin + Offset(-s * 0.055, -s * 0.045);
      final podTip = origin + Offset(-s * 0.004, -s * 0.085);
      canvas.drawPath(
        hojaPath(podBase, podTip, s * 0.02),
        Paint()..color = CorazonColors.gold,
      );
      canvas.drawLine(
        podBase,
        podTip,
        Paint()
          ..strokeWidth = math.max(0.8, s * 0.0022)
          ..color = CorazonColors.goldDeep.withValues(alpha: 0.6),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _HeroTuluaPainter oldDelegate) =>
      oldDelegate.accent != accent || oldDelegate.animation != animation;
}
