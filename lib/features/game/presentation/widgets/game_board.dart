import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/glass_panel.dart';
import '../../domain/entities/level.dart';
import '../../domain/entities/tile.dart';
import '../../domain/services/light_network.dart';
import 'puzzle_tile.dart';

/// Tablero de juego: placa de vidrio, cuadrícula de piezas y arte ambiental.
class GameBoard extends StatefulWidget {
  const GameBoard({
    super.key,
    required this.level,
    required this.tiles,
    required this.turns,
    required this.flow,
    required this.accent,
    required this.motionEnabled,
    required this.boardEpoch,
    required this.onRotate,
    required this.canRotateAt,
    this.hintedTileIndex,
    this.hintSequence = 0,
    this.maxWidth = 600,
  });

  final Level level;
  final List<Tile> tiles;
  final List<int> turns;
  final LightFlow flow;
  final Color accent;
  final bool motionEnabled;
  final int boardEpoch;
  final ValueChanged<int> onRotate;
  final bool Function(int index) canRotateAt;
  final int? hintedTileIndex;
  final int hintSequence;
  final double maxWidth;

  @override
  State<GameBoard> createState() => _GameBoardState();
}

class _GameBoardState extends State<GameBoard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _flowController;

  @override
  void initState() {
    super.initState();
    _flowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3400),
      value: 0.32,
    );
    if (widget.motionEnabled) _flowController.repeat();
  }

  @override
  void didUpdateWidget(covariant GameBoard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.motionEnabled == oldWidget.motionEnabled) return;
    if (widget.motionEnabled) {
      _flowController.repeat();
    } else {
      _flowController.stop();
    }
  }

  @override
  void dispose() {
    _flowController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final level = widget.level;
    final accent = widget.accent;
    final radius = 21.0;

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: widget.maxWidth),
        child: GlassPanel(
          padding: const EdgeInsets.all(9),
          borderRadius: 30,
          borderColor: accent.withValues(alpha: 0.2),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[
              const Color(0xFF0C1231).withValues(alpha: 0.95),
              const Color(0xFF111A3C).withValues(alpha: 0.93),
              const Color(0xFF1B1541).withValues(alpha: 0.93),
            ],
          ),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: const Color(0xFF01030C).withValues(alpha: 0.52),
              blurRadius: 46,
              offset: const Offset(0, 24),
            ),
            BoxShadow(
              color: accent.withValues(alpha: 0.12),
              blurRadius: 72,
              spreadRadius: 2,
            ),
          ],
          child: ClipRRect(
            borderRadius: BorderRadius.circular(radius),
            child: Stack(
              children: <Widget>[
                Positioned.fill(
                  child: CustomPaint(
                    painter: _BoardBackdropPainter(accent: accent),
                  ),
                ),
                AspectRatio(
                  aspectRatio: level.width / level.height,
                  child: Column(
                    children: <Widget>[
                      for (var row = 0; row < level.height; row++)
                        Expanded(
                          child: Row(
                            children: <Widget>[
                              for (
                                var column = 0;
                                column < level.width;
                                column++
                              )
                                Expanded(child: _buildCell(row, column)),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCell(int row, int column) {
    final level = widget.level;
    final index = level.indexOf(row, column);
    final tile = widget.tiles[index];

    if (tile.isEmpty) {
      return ExcludeSemantics(
        child: CustomPaint(
          painter: _EmptyCellPainter(
            seed: level.id * 977 + index * 31,
            accent: widget.accent,
          ),
        ),
      );
    }

    final powered = widget.flow.isPowered(index);
    final highlighted = widget.hintedTileIndex == index;
    return PuzzleTile(
      key: ValueKey<String>('tile-${level.id}-${widget.boardEpoch}-$index'),
      type: tile.type,
      turns: widget.turns[index],
      powered: powered,
      accent: widget.accent,
      canRotate: widget.canRotateAt(index),
      onTap: () => widget.onRotate(index),
      pulse: widget.motionEnabled ? _flowController : null,
      highlighted: highlighted,
      hintToken: widget.hintSequence,
      semanticLabel: _semanticLabel(row, column, tile, powered, highlighted),
    );
  }

  String _semanticLabel(
    int row,
    int column,
    Tile tile,
    bool powered,
    bool highlighted,
  ) {
    final position = 'Fila ${row + 1}, columna ${column + 1}';
    final kind = switch (tile.type) {
      TileType.source => 'fuente de luz',
      TileType.bulb => powered ? 'farol encendido' : 'farol apagado',
      TileType.straight =>
        powered ? 'conducto recto con luz' : 'conducto recto',
      TileType.elbow => powered ? 'codo con luz' : 'codo',
      TileType.tee => powered ? 'cruce en T con luz' : 'cruce en T',
      TileType.empty => 'celda vacía',
    };
    final prefix = highlighted ? 'Pista. ' : '';
    return '$prefix$position: $kind.';
  }
}

class _BoardBackdropPainter extends CustomPainter {
  const _BoardBackdropPainter({required this.accent});

  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            Color.lerp(const Color(0xFF0B1130), accent, 0.08)!,
            const Color(0xFF101738),
            Color.lerp(const Color(0xFF151236), LumenColors.iris, 0.08)!,
          ],
          stops: const <double>[0, 0.55, 1],
        ).createShader(rect),
    );

    canvas.drawCircle(
      Offset(size.width * 0.08, size.height * 0.02),
      size.longestSide * 0.55,
      Paint()
        ..shader =
            RadialGradient(
              colors: <Color>[
                accent.withValues(alpha: 0.17),
                accent.withValues(alpha: 0),
              ],
            ).createShader(
              Rect.fromCircle(
                center: Offset(size.width * 0.08, size.height * 0.02),
                radius: size.longestSide * 0.55,
              ),
            ),
    );
    canvas.drawCircle(
      Offset(size.width * 0.95, size.height * 0.98),
      size.longestSide * 0.6,
      Paint()
        ..shader =
            RadialGradient(
              colors: <Color>[
                LumenColors.iris.withValues(alpha: 0.16),
                LumenColors.iris.withValues(alpha: 0),
              ],
            ).createShader(
              Rect.fromCircle(
                center: Offset(size.width * 0.95, size.height * 0.98),
                radius: size.longestSide * 0.6,
              ),
            ),
    );

    final random = math.Random(4815);
    final starPaint = Paint();
    for (var i = 0; i < 42; i++) {
      final dx = random.nextDouble() * size.width;
      final dy = random.nextDouble() * size.height;
      final radius = 0.4 + random.nextDouble() * 0.9;
      starPaint.color = Colors.white.withValues(
        alpha: 0.06 + random.nextDouble() * 0.14,
      );
      canvas.drawCircle(Offset(dx, dy), radius, starPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _BoardBackdropPainter oldDelegate) =>
      oldDelegate.accent != accent;
}

class _EmptyCellPainter extends CustomPainter {
  const _EmptyCellPainter({required this.seed, required this.accent});

  final int seed;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    if (s <= 0) return;
    final random = math.Random(seed);

    for (var i = 0; i < 2; i++) {
      final center = Offset(
        size.width * (0.18 + random.nextDouble() * 0.64),
        size.height * (0.18 + random.nextDouble() * 0.64),
      );
      final radius = s * (0.035 + random.nextDouble() * 0.05);
      final color = i == 0 ? accent : Colors.white;
      final alpha = i == 0
          ? 0.14 + random.nextDouble() * 0.14
          : 0.1 + random.nextDouble() * 0.16;

      final path = Path();
      for (var p = 0; p < 8; p++) {
        final r = p.isEven ? radius : radius * 0.3;
        final angle = p * math.pi / 4;
        final point = center + Offset(math.cos(angle), math.sin(angle)) * r;
        if (p == 0) {
          path.moveTo(point.dx, point.dy);
        } else {
          path.lineTo(point.dx, point.dy);
        }
      }
      path.close();
      canvas.drawPath(path, Paint()..color = color.withValues(alpha: alpha));
    }
  }

  @override
  bool shouldRepaint(covariant _EmptyCellPainter oldDelegate) =>
      oldDelegate.seed != seed || oldDelegate.accent != accent;
}
