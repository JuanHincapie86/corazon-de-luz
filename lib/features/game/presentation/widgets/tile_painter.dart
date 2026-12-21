import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/tile.dart';

/// Dibuja una pieza de Lumen en su orientación canónica. La rotación visual la
/// aplica el widget con [AnimatedRotation], de modo que el pintor no necesita
/// conocer el ángulo actual.
class TilePainter extends CustomPainter {
  TilePainter({
    required this.type,
    required this.powered,
    required this.accent,
    this.pulse,
  }) : super(repaint: powered ? pulse : null);

  final TileType type;
  final bool powered;
  final Color accent;

  /// Animación opcional (0..1) para pulsos de luz y respiración de faroles.
  final Animation<double>? pulse;

  static const Color _casing = Color(0xFF070C20);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    if (s <= 0) return;

    switch (type) {
      case TileType.empty:
        return;
      case TileType.source:
        _paintSource(canvas, size, s);
      case TileType.bulb:
        _paintBulb(canvas, size, s);
      case TileType.straight:
        _paintConduit(canvas, size, s, Ports.north | Ports.south);
      case TileType.elbow:
        _paintConduit(canvas, size, s, Ports.north | Ports.east);
      case TileType.tee:
        _paintConduit(canvas, size, s, Ports.north | Ports.east | Ports.south);
    }
  }

  // ── Placas ───────────────────────────────────────────────────────────

  void _paintPlate(
    Canvas canvas,
    Size size,
    double s, {
    required Color top,
    required Color bottom,
    required Color border,
    Color? glowColor,
    double glowAlpha = 0.18,
  }) {
    final rect = Rect.fromLTWH(s * 0.055, s * 0.055, s * 0.89, s * 0.89);
    final radius = Radius.circular(s * 0.235);
    final rounded = RRect.fromRectAndRadius(rect, radius);

    if (glowColor != null) {
      canvas.drawRRect(
        rounded.inflate(s * 0.015),
        Paint()
          ..color = glowColor.withValues(alpha: glowAlpha)
          ..maskFilter = ui.MaskFilter.blur(ui.BlurStyle.normal, s * 0.075),
      );
    }

    canvas.drawRRect(
      rounded,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[top, bottom],
        ).createShader(rect),
    );

    // Brillo interior superior, como si la placa fuese de vidrio pulido.
    canvas.drawRRect(
      rounded.deflate(s * 0.022),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.018
        ..color = Colors.white.withValues(alpha: 0.075),
    );

    canvas.drawRRect(
      rounded,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.024
        ..color = border,
    );
  }

  // ── Conductos ────────────────────────────────────────────────────────

  void _paintConduit(Canvas canvas, Size size, double s, int ports) {
    const Color top = Color(0xFF1D284F);
    const Color bottom = Color(0xFF111833);
    _paintPlate(
      canvas,
      size,
      s,
      top: powered ? Color.lerp(accent, const Color(0xFF22305B), 0.70)! : top,
      bottom: powered
          ? Color.lerp(accent, const Color(0xFF0D1532), 0.84)!
          : bottom,
      border: powered
          ? accent.withValues(alpha: 0.46)
          : Colors.white.withValues(alpha: 0.085),
      glowColor: powered ? accent : null,
      glowAlpha: 0.16,
    );

    final paths = _pathsForPorts(size, ports);
    final hasHub = _bitCount(ports) >= 3;
    _paintTube(
      canvas,
      size,
      paths,
      hasHub: hasHub,
      powered: powered,
      body: powered
          ? Color.lerp(accent, LumenColors.ink, 0.4)!
          : const Color(0xFF2B3864),
      core: powered ? accent : const Color(0xFF4C5B98),
      highlight: powered
          ? LumenAccents.lighten(accent, 0.78)
          : const Color(0xFFAAB8E8),
      highlightAlpha: powered ? 0.95 : 0.55,
      glowColor: powered ? accent : null,
    );

    if (powered && pulse != null) {
      _paintPulses(canvas, size, s, paths);
    }
  }

  void _paintTube(
    Canvas canvas,
    Size size,
    List<Path> paths, {
    required bool hasHub,
    required bool powered,
    required Color body,
    required Color core,
    required Color highlight,
    required double highlightAlpha,
    Color? glowColor,
    Color casing = _casing,
  }) {
    final s = size.shortestSide;
    final center = Offset(size.width / 2, size.height / 2);

    if (glowColor != null) {
      canvas.drawCircle(
        center,
        s * 0.3,
        Paint()
          ..color = glowColor.withValues(alpha: 0.15)
          ..maskFilter = ui.MaskFilter.blur(ui.BlurStyle.normal, s * 0.11),
      );
      _strokePaths(
        canvas,
        paths,
        s * 0.275,
        glowColor.withValues(alpha: 0.45),
        blurSigma: s * 0.06,
      );
    }

    if (hasHub) {
      canvas.drawCircle(center, s * 0.14, Paint()..color = casing);
    }
    _strokePaths(canvas, paths, s * 0.23, casing);

    if (hasHub) {
      canvas.drawCircle(center, s * 0.113, Paint()..color = body);
    }
    _strokePaths(canvas, paths, s * 0.175, body);

    if (hasHub) {
      canvas.drawCircle(center, s * 0.078, Paint()..color = core);
    }
    _strokePaths(canvas, paths, s * 0.105, core);

    if (powered) {
      if (hasHub) {
        canvas.drawCircle(
          center,
          s * 0.036,
          Paint()..color = highlight.withValues(alpha: 0.92),
        );
      }
      _strokePaths(canvas, paths, s * 0.043, highlight.withValues(alpha: 0.95));
    } else if (hasHub) {
      _strokePaths(canvas, paths, s * 0.036, highlight.withValues(alpha: 0.5));
    } else {
      _strokePaths(
        canvas,
        paths,
        s * 0.035,
        highlight.withValues(alpha: highlightAlpha),
      );
    }
  }

  void _strokePaths(
    Canvas canvas,
    List<Path> paths,
    double width,
    Color color, {
    double? blurSigma,
  }) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = color;
    if (blurSigma != null) {
      paint.maskFilter = ui.MaskFilter.blur(ui.BlurStyle.normal, blurSigma);
    }
    for (final path in paths) {
      canvas.drawPath(path, paint);
    }
  }

  void _paintPulses(Canvas canvas, Size size, double s, List<Path> paths) {
    final phase = pulse?.value ?? 0;
    final light = LumenAccents.lighten(accent, 0.82);
    for (var index = 0; index < paths.length; index++) {
      final path = paths[index];
      for (final metric in path.computeMetrics()) {
        if (metric.length <= 0) continue;
        final t = (phase + index * 0.31) % 1.0;
        final fade = math.sin(math.pi * t).clamp(0.0, 1.0).toDouble();
        if (fade < 0.08) continue;
        final tangent = metric.getTangentForOffset(metric.length * t);
        if (tangent == null) continue;

        canvas.drawCircle(
          tangent.position,
          s * 0.07,
          Paint()
            ..color = accent.withValues(alpha: 0.42 * fade)
            ..maskFilter = ui.MaskFilter.blur(ui.BlurStyle.normal, s * 0.026),
        );
        canvas.drawCircle(
          tangent.position,
          s * 0.031,
          Paint()..color = light.withValues(alpha: 0.95 * fade),
        );
        canvas.drawCircle(
          tangent.position,
          s * 0.016,
          Paint()..color = Colors.white.withValues(alpha: 0.96 * fade),
        );
      }
    }
  }

  // ── Fuente ───────────────────────────────────────────────────────────

  void _paintSource(Canvas canvas, Size size, double s) {
    final phase = pulse?.value ?? 0;
    final breath = pulse == null
        ? 1.0
        : (0.88 + 0.12 * math.sin(phase * math.pi * 2)).toDouble();
    final center = Offset(size.width / 2, size.height / 2);

    _paintPlate(
      canvas,
      size,
      s,
      top: const Color(0xFF3D305C),
      bottom: const Color(0xFF241F46),
      border: LumenColors.gold.withValues(alpha: 0.38),
      glowColor: LumenColors.gold,
      glowAlpha: 0.13,
    );

    final stub = _pathsForPorts(size, Ports.north);
    _paintTube(
      canvas,
      size,
      stub,
      hasHub: false,
      powered: true,
      body: const Color(0xFF8F532F),
      core: LumenColors.gold,
      highlight: const Color(0xFFFFF5DC),
      highlightAlpha: 0.95,
      glowColor: LumenColors.gold,
      casing: const Color(0xFF2A1714),
    );

    // Halo cálido.
    canvas.drawCircle(
      center,
      s * 0.36,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            LumenColors.gold.withValues(alpha: 0.46 * breath),
            LumenColors.gold.withValues(alpha: 0.14 * breath),
            Colors.transparent,
          ],
          stops: const <double>[0, 0.45, 1],
        ).createShader(Rect.fromCircle(center: center, radius: s * 0.36)),
    );

    // Rayos cortos alrededor del núcleo.
    final rayPaint = Paint()
      ..color = LumenColors.gold.withValues(alpha: 0.62)
      ..strokeWidth = s * 0.026
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 8; i++) {
      final angle = i * math.pi / 4 + phase * math.pi * 0.25;
      final inner = s * (i.isEven ? 0.215 : 0.2);
      final outer = s * (i.isEven ? 0.275 : 0.245);
      canvas.drawLine(
        center + Offset(math.cos(angle), math.sin(angle)) * inner,
        center + Offset(math.cos(angle), math.sin(angle)) * outer,
        rayPaint,
      );
    }

    final orbRadius = s * 0.155;
    canvas.drawCircle(
      center,
      orbRadius,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.35, -0.4),
          radius: 1.05,
          colors: const <Color>[
            Color(0xFFFFFFFF),
            Color(0xFFFFF0C2),
            Color(0xFFFFD17B),
            Color(0xFFF09A55),
          ],
          stops: const <double>[0, 0.32, 0.7, 1],
        ).createShader(Rect.fromCircle(center: center, radius: orbRadius)),
    );
    canvas.drawCircle(
      center,
      orbRadius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.02
        ..color = Colors.white.withValues(alpha: 0.32),
    );
    canvas.drawCircle(
      center + Offset(-s * 0.05, -s * 0.06),
      s * 0.033,
      Paint()..color = Colors.white.withValues(alpha: 0.7),
    );
  }

  // ── Farol ────────────────────────────────────────────────────────────

  void _paintBulb(Canvas canvas, Size size, double s) {
    final phase = pulse?.value ?? 0;
    final center = Offset(size.width / 2, size.height / 2);
    final breath = powered && pulse != null
        ? (0.86 + 0.14 * math.sin(phase * math.pi * 2 + 0.7)).toDouble()
        : 1.0;

    _paintPlate(
      canvas,
      size,
      s,
      top: powered
          ? Color.lerp(LumenColors.gold, const Color(0xFF3C2B4F), 0.72)!
          : const Color(0xFF1C2649),
      bottom: powered
          ? Color.lerp(LumenColors.gold, const Color(0xFF211A3A), 0.85)!
          : const Color(0xFF111732),
      border: powered
          ? LumenColors.gold.withValues(alpha: 0.55)
          : accent.withValues(alpha: 0.2),
      glowColor: powered ? LumenColors.gold : null,
      glowAlpha: 0.18,
    );

    final stub = _pathsForPorts(size, Ports.north);
    if (powered) {
      _paintTube(
        canvas,
        size,
        stub,
        hasHub: false,
        powered: true,
        body: const Color(0xFF8F532F),
        core: LumenColors.gold,
        highlight: const Color(0xFFFFF5DC),
        highlightAlpha: 0.95,
        glowColor: LumenColors.gold,
        casing: const Color(0xFF2A1714),
      );
    } else {
      _paintTube(
        canvas,
        size,
        stub,
        hasHub: false,
        powered: false,
        body: Color.lerp(accent, LumenColors.ink, 0.66)!,
        core: Color.lerp(accent, LumenColors.ink, 0.26)!,
        highlight: LumenAccents.lighten(accent, 0.68),
        highlightAlpha: 0.6,
      );
    }

    // Pétalos tenues alrededor de la cápsula.
    final petalPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.026
      ..strokeCap = StrokeCap.round
      ..color = (powered ? LumenColors.gold : accent).withValues(
        alpha: powered ? 0.7 : 0.35,
      );
    for (var i = 0; i < 4; i++) {
      final angle = i * math.pi / 2 + math.pi / 4;
      final arcCenter =
          center + Offset(math.cos(angle), math.sin(angle)) * s * 0.198;
      final rect = Rect.fromCircle(center: arcCenter, radius: s * 0.058);
      canvas.drawArc(
        rect,
        angle - math.pi * 0.58,
        math.pi * 1.16,
        false,
        petalPaint,
      );
    }

    if (powered) {
      // Halo dorado.
      canvas.drawCircle(
        center,
        s * 0.36,
        Paint()
          ..shader = RadialGradient(
            colors: <Color>[
              LumenColors.gold.withValues(alpha: 0.52 * breath),
              LumenColors.gold.withValues(alpha: 0.16 * breath),
              Colors.transparent,
            ],
            stops: const <double>[0, 0.45, 1],
          ).createShader(Rect.fromCircle(center: center, radius: s * 0.36)),
      );

      final radius = s * 0.17;
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..shader = RadialGradient(
            center: const Alignment(-0.32, -0.38),
            radius: 1.0,
            colors: const <Color>[
              Color(0xFFFFFFFF),
              Color(0xFFFFF4CE),
              Color(0xFFFFD17C),
              Color(0xFFF39B55),
            ],
            stops: const <double>[0, 0.33, 0.72, 1],
          ).createShader(Rect.fromCircle(center: center, radius: radius)),
      );
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = s * 0.02
          ..color = Colors.white.withValues(alpha: 0.34),
      );
      canvas.drawCircle(
        center + Offset(-s * 0.055, -s * 0.06),
        s * 0.034,
        Paint()..color = Colors.white.withValues(alpha: 0.78),
      );
    } else {
      final radius = s * 0.15;
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..shader = RadialGradient(
            center: const Alignment(-0.35, -0.4),
            colors: <Color>[
              Color.lerp(accent, const Color(0xFF1B2650), 0.7)!,
              const Color(0xFF0E1530),
            ],
          ).createShader(Rect.fromCircle(center: center, radius: radius)),
      );
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = s * 0.026
          ..color = accent.withValues(alpha: 0.48),
      );
      canvas.drawCircle(
        center + Offset(-s * 0.05, -s * 0.055),
        s * 0.027,
        Paint()..color = Colors.white.withValues(alpha: 0.3),
      );
    }
  }

  // ── Geometría ────────────────────────────────────────────────────────

  static const List<Offset> _cards = <Offset>[
    Offset(0, -1),
    Offset(1, 0),
    Offset(0, 1),
    Offset(-1, 0),
  ];

  List<Path> _pathsForPorts(Size size, int ports) {
    final directions = <int>[
      for (var d = 0; d < 4; d++)
        if (ports & (1 << d) != 0) d,
    ];
    final center = Offset(size.width / 2, size.height / 2);

    if (directions.isEmpty) return const <Path>[];
    if (directions.length == 1) {
      return <Path>[
        Path()
          ..moveTo(
            _edge(size, directions.first).dx,
            _edge(size, directions.first).dy,
          )
          ..lineTo(center.dx, center.dy),
      ];
    }
    if (directions.length == 2) {
      final first = directions[0];
      final second = directions[1];
      if ((first + 2) % 4 == second) {
        final start = _edge(size, first);
        final end = _edge(size, second);
        return <Path>[
          Path()
            ..moveTo(start.dx, start.dy)
            ..lineTo(end.dx, end.dy),
        ];
      }
      return <Path>[_roundedElbowPath(size, first, second)];
    }
    if (directions.length == 3) {
      return <Path>[
        for (final direction in directions)
          Path()
            ..moveTo(_edge(size, direction).dx, _edge(size, direction).dy)
            ..lineTo(center.dx, center.dy),
      ];
    }
    // Cruz (no se usa en la campaña, pero queda soportada).
    return <Path>[
      Path()
        ..moveTo(_edge(size, 0).dx, _edge(size, 0).dy)
        ..lineTo(_edge(size, 2).dx, _edge(size, 2).dy),
      Path()
        ..moveTo(_edge(size, 1).dx, _edge(size, 1).dy)
        ..lineTo(_edge(size, 3).dx, _edge(size, 3).dy),
    ];
  }

  Offset _edge(Size size, int direction) => switch (direction) {
    0 => Offset(size.width / 2, 0),
    1 => Offset(size.width, size.height / 2),
    2 => Offset(size.width / 2, size.height),
    _ => Offset(0, size.height / 2),
  };

  Path _roundedElbowPath(Size size, int first, int second) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.shortestSide * 0.16;
    final start = _edge(size, first);
    final end = _edge(size, second);
    final a = center + _cards[first] * radius;
    final b = center + _cards[second] * radius;
    return Path()
      ..moveTo(start.dx, start.dy)
      ..lineTo(a.dx, a.dy)
      ..quadraticBezierTo(center.dx, center.dy, b.dx, b.dy)
      ..lineTo(end.dx, end.dy);
  }

  static int _bitCount(int value) {
    var count = 0;
    for (var i = 0; i < 4; i++) {
      if (value & (1 << i) != 0) count++;
    }
    return count;
  }

  @override
  bool shouldRepaint(covariant TilePainter oldDelegate) =>
      oldDelegate.type != type ||
      oldDelegate.powered != powered ||
      oldDelegate.accent != accent ||
      oldDelegate.pulse != pulse;
}
