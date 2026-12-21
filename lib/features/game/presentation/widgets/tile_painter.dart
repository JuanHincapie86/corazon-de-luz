import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/tile.dart';

/// Dibuja una pieza de «Corazón de Luz» como una baldoza esmaltada: placa de
/// cerámica crema, relieve cálido y tubos de esmalte que se encienden con el
/// acento del capítulo. La orientación canónica se pinta aquí; el widget aplica
/// la rotación visual con `AnimatedRotation`.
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

  static const Color _creamTop = Color(0xFFFFF8E9);
  static const Color _creamBottom = Color(0xFFECD4AD);
  static const Color _darkEdge = Color(0xFF1F4238);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    if (s <= 0) return;
    switch (type) {
      case TileType.empty:
        return;
      case TileType.source:
        _paintSun(canvas, size, s);
      case TileType.bulb:
        _paintFarol(canvas, size, s);
      case TileType.straight:
        _paintConduit(canvas, size, s, Ports.north | Ports.south);
      case TileType.elbow:
        _paintConduit(canvas, size, s, Ports.north | Ports.east);
      case TileType.tee:
        _paintConduit(canvas, size, s, Ports.north | Ports.east | Ports.south);
    }
  }

  // ── Placas de cerámica ───────────────────────────────────────────────

  void _paintPlate(
    Canvas canvas,
    Size size,
    double s, {
    required Color top,
    required Color bottom,
    required Color border,
    required Color corner,
    Color? glowColor,
    double glowAlpha = 0.2,
  }) {
    final rect = Rect.fromLTWH(s * 0.055, s * 0.055, s * 0.89, s * 0.89);
    final radius = Radius.circular(s * 0.235);
    final rounded = RRect.fromRectAndRadius(rect, radius);

    // Sombra sobre el tablero verde.
    canvas.drawRRect(
      rounded.shift(Offset(0, s * 0.022)),
      Paint()
        ..color = CorazonColors.boardDeep.withValues(alpha: 0.42)
        ..maskFilter = ui.MaskFilter.blur(ui.BlurStyle.normal, s * 0.035),
    );

    if (glowColor != null) {
      canvas.drawRRect(
        rounded.inflate(s * 0.02),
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

    // Luz de esmalte en el borde superior.
    canvas.drawRRect(
      rounded.deflate(s * 0.022),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.018
        ..color = Colors.white.withValues(alpha: 0.5),
    );
    canvas.drawRRect(
      rounded,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.028
        ..color = border,
    );

    // Cuatro puntos de esmalte en las esquinas.
    final dotPaint = Paint()..color = corner;
    for (final dx in <double>[-1, 1]) {
      for (final dy in <double>[-1, 1]) {
        canvas.drawCircle(
          Offset(
            rect.center.dx + dx * (rect.width / 2 - s * 0.125),
            rect.center.dy + dy * (rect.height / 2 - s * 0.125),
          ),
          s * 0.018,
          dotPaint,
        );
      }
    }
  }

  // ── Conductos ────────────────────────────────────────────────────────

  void _paintConduit(Canvas canvas, Size size, double s, int ports) {
    _paintPlate(
      canvas,
      size,
      s,
      top: powered ? Color.lerp(_creamTop, accent, 0.13)! : _creamTop,
      bottom: powered ? Color.lerp(_creamBottom, accent, 0.2)! : _creamBottom,
      border: powered ? accent.withValues(alpha: 0.9) : const Color(0xFFC29A61),
      corner: powered
          ? accent.withValues(alpha: 0.85)
          : CorazonColors.cocoa.withValues(alpha: 0.35),
      glowColor: powered ? accent : null,
      glowAlpha: 0.24,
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
          ? Color.lerp(accent, CorazonColors.ink, 0.28)!
          : const Color(0xFF3B6D5A),
      core: powered
          ? Color.lerp(accent, Colors.white, 0.16)!
          : const Color(0xFF6C9B84),
      highlight: powered
          ? Color.lerp(accent, Colors.white, 0.82)!
          : const Color(0xFFDCE8D6),
      highlightAlpha: powered ? 0.95 : 0.55,
      glowColor: powered ? accent : null,
      casing: powered
          ? Color.lerp(accent, CorazonColors.ink, 0.62)!
          : _darkEdge,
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
    required Color casing,
    Color? glowColor,
  }) {
    final s = size.shortestSide;
    final center = Offset(size.width / 2, size.height / 2);

    if (glowColor != null) {
      canvas.drawCircle(
        center,
        s * 0.3,
        Paint()
          ..shader = RadialGradient(
            colors: <Color>[
              glowColor.withValues(alpha: 0.36),
              glowColor.withValues(alpha: 0),
            ],
          ).createShader(Rect.fromCircle(center: center, radius: s * 0.3)),
      );
      _strokePaths(
        canvas,
        paths,
        s * 0.26,
        glowColor.withValues(alpha: 0.55),
        blurSigma: s * 0.055,
      );
    }

    // Sombra de la tubería sobre la cerámica.
    if (!powered) {
      _strokePaths(
        canvas,
        paths,
        s * 0.24,
        CorazonColors.cocoa.withValues(alpha: 0.2),
        offset: Offset(0, s * 0.018),
        blurSigma: s * 0.012,
      );
    }

    if (hasHub) {
      canvas.drawCircle(center, s * 0.14, Paint()..color = casing);
    }
    _strokePaths(canvas, paths, s * 0.225, casing);

    if (hasHub) {
      canvas.drawCircle(center, s * 0.112, Paint()..color = body);
    }
    _strokePaths(canvas, paths, s * 0.17, body);

    if (hasHub) {
      canvas.drawCircle(center, s * 0.076, Paint()..color = core);
    }
    _strokePaths(canvas, paths, s * 0.1, core);

    if (powered) {
      if (hasHub) {
        canvas.drawCircle(
          center,
          s * 0.036,
          Paint()..color = highlight.withValues(alpha: 0.95),
        );
      }
      _strokePaths(canvas, paths, s * 0.042, highlight.withValues(alpha: 0.95));
    } else if (hasHub) {
      canvas.drawCircle(
        center,
        s * 0.03,
        Paint()..color = highlight.withValues(alpha: 0.55),
      );
    } else {
      _strokePaths(
        canvas,
        paths,
        s * 0.034,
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
    Offset offset = Offset.zero,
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
      final shifted = offset == Offset.zero ? path : path.shift(offset);
      canvas.drawPath(shifted, paint);
    }
  }

  void _paintPulses(Canvas canvas, Size size, double s, List<Path> paths) {
    final phase = pulse?.value ?? 0;
    final light = Color.lerp(accent, Colors.white, 0.86)!;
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
          s * 0.075,
          Paint()
            ..color = accent.withValues(alpha: 0.45 * fade)
            ..maskFilter = ui.MaskFilter.blur(ui.BlurStyle.normal, s * 0.028),
        );
        canvas.drawCircle(
          tangent.position,
          s * 0.032,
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

  // ── Sol (fuente) ─────────────────────────────────────────────────────

  void _paintSun(Canvas canvas, Size size, double s) {
    final phase = pulse?.value ?? 0;
    final breath = pulse == null
        ? 1.0
        : (0.9 + 0.1 * math.sin(phase * math.pi * 2)).toDouble();
    final center = Offset(size.width / 2, size.height / 2);

    _paintPlate(
      canvas,
      size,
      s,
      top: const Color(0xFFFFE8B6),
      bottom: const Color(0xFFF2BC72),
      border: CorazonColors.goldDeep.withValues(alpha: 0.85),
      corner: CorazonColors.red.withValues(alpha: 0.65),
      glowColor: CorazonColors.gold,
      glowAlpha: 0.3,
    );

    final stub = _pathsForPorts(size, Ports.north);
    _paintTube(
      canvas,
      size,
      stub,
      hasHub: false,
      powered: true,
      body: const Color(0xFF9A5225),
      core: const Color(0xFFF3B24B),
      highlight: const Color(0xFFFFF3D2),
      highlightAlpha: 0.95,
      glowColor: CorazonColors.gold,
      casing: const Color(0xFF4A2517),
    );

    // Halo cálido.
    canvas.drawCircle(
      center,
      s * 0.38 * breath,
      Paint()
        ..shader =
            RadialGradient(
              colors: <Color>[
                CorazonColors.gold.withValues(alpha: 0.5 * breath),
                CorazonColors.orange.withValues(alpha: 0.16 * breath),
                Colors.transparent,
              ],
              stops: const <double>[0, 0.48, 1],
            ).createShader(
              Rect.fromCircle(center: center, radius: s * 0.38 * breath),
            ),
    );

    // Rayos del sol.
    final rayPaint = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = s * 0.036
      ..color = const Color(0xFFB96A26).withValues(alpha: 0.92);
    for (var i = 0; i < 10; i++) {
      final angle = i * math.pi * 2 / 10 + phase * math.pi * 0.35;
      final long = i.isEven;
      final inner = s * (long ? 0.205 : 0.195);
      final outer = s * (long ? 0.285 : 0.25);
      canvas.drawLine(
        center + Offset(math.cos(angle), math.sin(angle)) * inner,
        center + Offset(math.cos(angle), math.sin(angle)) * outer,
        rayPaint,
      );
    }

    final discRadius = s * 0.15;
    canvas.drawCircle(
      center,
      discRadius,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.35, -0.4),
          radius: 1.05,
          colors: <Color>[
            Color(0xFFFFFFFF),
            Color(0xFFFFF2C5),
            Color(0xFFF8BE58),
            Color(0xFFE38E38),
          ],
          stops: <double>[0, 0.32, 0.72, 1],
        ).createShader(Rect.fromCircle(center: center, radius: discRadius)),
    );
    canvas.drawCircle(
      center,
      discRadius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.02
        ..color = Colors.white.withValues(alpha: 0.35),
    );
    canvas.drawCircle(
      center + Offset(-s * 0.052, -s * 0.06),
      s * 0.034,
      Paint()..color = Colors.white.withValues(alpha: 0.72),
    );
  }

  // ── Farol (meta) ─────────────────────────────────────────────────────

  void _paintFarol(Canvas canvas, Size size, double s) {
    final phase = pulse?.value ?? 0;
    final center = Offset(size.width / 2, size.height / 2 - s * 0.005);
    final breath = powered && pulse != null
        ? (0.88 + 0.12 * math.sin(phase * math.pi * 2 + 0.7)).toDouble()
        : 1.0;

    _paintPlate(
      canvas,
      size,
      s,
      top: powered
          ? Color.lerp(_creamTop, CorazonColors.gold, 0.2)!
          : _creamTop,
      bottom: powered
          ? Color.lerp(_creamBottom, CorazonColors.gold, 0.32)!
          : _creamBottom,
      border: powered
          ? CorazonColors.goldDeep.withValues(alpha: 0.85)
          : accent.withValues(alpha: 0.38),
      corner: powered
          ? CorazonColors.red.withValues(alpha: 0.65)
          : accent.withValues(alpha: 0.55),
      glowColor: powered ? CorazonColors.gold : null,
      glowAlpha: 0.28,
    );

    final stub = _pathsForPorts(size, Ports.north);
    if (powered) {
      _paintTube(
        canvas,
        size,
        stub,
        hasHub: false,
        powered: true,
        body: const Color(0xFF9A5225),
        core: const Color(0xFFF3B24B),
        highlight: const Color(0xFFFFF3D2),
        highlightAlpha: 0.95,
        glowColor: CorazonColors.gold,
        casing: const Color(0xFF4A2517),
      );
    } else {
      _paintTube(
        canvas,
        size,
        stub,
        hasHub: false,
        powered: false,
        body: Color.lerp(accent, CorazonColors.ink, 0.5)!,
        core: Color.lerp(accent, CorazonColors.white, 0.1)!,
        highlight: Color.lerp(accent, CorazonColors.white, 0.72)!,
        highlightAlpha: 0.65,
        casing: _darkEdge,
      );
    }

    final bodyRect = Rect.fromCenter(
      center: center,
      width: s * 0.255,
      height: s * 0.3,
    );

    if (powered) {
      canvas.drawCircle(
        center,
        s * 0.4 * breath,
        Paint()
          ..shader =
              RadialGradient(
                colors: <Color>[
                  CorazonColors.gold.withValues(alpha: 0.62 * breath),
                  CorazonColors.orange.withValues(alpha: 0.2 * breath),
                  Colors.transparent,
                ],
                stops: const <double>[0, 0.48, 1],
              ).createShader(
                Rect.fromCircle(center: center, radius: s * 0.4 * breath),
              ),
      );
    }

    // Cuerpo del farol.
    canvas.drawOval(
      bodyRect,
      Paint()
        ..shader =
            (powered
                    ? const RadialGradient(
                        center: Alignment(-0.32, -0.36),
                        radius: 1.05,
                        colors: <Color>[
                          Color(0xFFFFFFFF),
                          Color(0xFFFFF2C4),
                          Color(0xFFF7B953),
                          Color(0xFFDD8230),
                        ],
                        stops: <double>[0, 0.3, 0.72, 1],
                      )
                    : const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: <Color>[
                          Color(0xFFF7E8CF),
                          Color(0xFFE7D0AA),
                          Color(0xFFCEB086),
                        ],
                      ))
                .createShader(bodyRect),
    );
    canvas.drawOval(
      bodyRect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.026
        ..color = powered
            ? const Color(0xFFB86A27)
            : CorazonColors.inkMuted.withValues(alpha: 0.68),
    );

    // Varillas curvas del farol.
    final ribPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.016
      ..strokeCap = StrokeCap.round
      ..color = powered
          ? const Color(0xFFC3782C).withValues(alpha: 0.45)
          : CorazonColors.inkMuted.withValues(alpha: 0.42);
    for (final direction in <double>[-1, 1]) {
      final rib = Path()
        ..moveTo(center.dx, bodyRect.top + s * 0.022)
        ..quadraticBezierTo(
          center.dx + direction * s * 0.15,
          center.dy,
          center.dx,
          bodyRect.bottom - s * 0.022,
        );
      canvas.drawPath(rib, ribPaint);
    }

    // Brillos.
    canvas.drawOval(
      Rect.fromCenter(
        center: center + Offset(-s * 0.045, -s * 0.055),
        width: s * 0.06,
        height: s * 0.085,
      ),
      Paint()..color = Colors.white.withValues(alpha: powered ? 0.72 : 0.3),
    );
    if (powered) {
      canvas.drawCircle(
        center + Offset(0, s * 0.005),
        s * 0.05,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.5)
          ..maskFilter = ui.MaskFilter.blur(ui.BlurStyle.normal, s * 0.025),
      );
    }

    // Tapas superior e inferior.
    final capPaint = Paint()
      ..color = powered ? const Color(0xFF8A4B23) : const Color(0xFF7B5B42);
    final capHighlight = Paint()
      ..color = powered ? const Color(0xFFF6C46B) : const Color(0xFFB69672);
    for (final isTop in <bool>[true, false]) {
      final capCenter = Offset(
        center.dx,
        isTop ? bodyRect.top + s * 0.008 : bodyRect.bottom - s * 0.008,
      );
      final capRect = RRect.fromRectAndRadius(
        Rect.fromCenter(center: capCenter, width: s * 0.115, height: s * 0.038),
        Radius.circular(s * 0.014),
      );
      canvas.drawRRect(capRect, capPaint);
      canvas.drawRRect(
        capRect.deflate(s * 0.008),
        Paint()
          ..color = capHighlight.color
          ..maskFilter = ui.MaskFilter.blur(ui.BlurStyle.normal, s * 0.004),
      );
    }

    // Borla del farol.
    final tasselTop = Offset(center.dx, bodyRect.bottom + s * 0.012);
    canvas.drawLine(
      tasselTop,
      tasselTop + Offset(0, s * 0.05),
      Paint()
        ..strokeWidth = s * 0.014
        ..strokeCap = StrokeCap.round
        ..color = powered ? CorazonColors.red : CorazonColors.inkMuted,
    );
    canvas.drawCircle(
      tasselTop + Offset(0, s * 0.062),
      s * 0.02,
      Paint()..color = powered ? CorazonColors.gold : CorazonColors.inkMuted,
    );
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
      final edge = _edge(size, directions.first);
      return <Path>[
        Path()
          ..moveTo(edge.dx, edge.dy)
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
