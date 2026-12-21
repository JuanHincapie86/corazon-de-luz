import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/corazon_button.dart';
import '../../../../core/widgets/paper_panel.dart';
import '../../../../core/widgets/star_rating_view.dart';
import '../../domain/entities/level.dart';
import '../../domain/entities/level_result.dart';

/// Celebración a pantalla completa al resolver un rincón: una tarjeta verde de
/// noche de feria con estrellas doradas, como un farol encendido.
class GameResultOverlay extends StatefulWidget {
  const GameResultOverlay({
    super.key,
    required this.level,
    required this.result,
    required this.accent,
    required this.nextTitle,
    required this.reduceMotion,
    required this.onPrimaryAction,
    required this.onReplay,
    required this.onLevels,
  });

  final Level level;
  final LevelResult result;
  final Color accent;
  final String? nextTitle;
  final bool reduceMotion;
  final VoidCallback onPrimaryAction;
  final VoidCallback onReplay;
  final VoidCallback onLevels;

  bool get hasNext => nextTitle != null;

  @override
  State<GameResultOverlay> createState() => _GameResultOverlayState();
}

class _GameResultOverlayState extends State<GameResultOverlay>
    with TickerProviderStateMixin {
  late final AnimationController _controller;
  late final AnimationController _confetti;
  bool _revealed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 720),
      value: 0,
    );
    _confetti = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 6800),
    );
    if (widget.reduceMotion) {
      _controller.value = 1;
      _revealed = true;
    } else {
      _confetti.repeat();
      // Un instante para contemplar el rincón recién iluminado.
      Future<void>.delayed(const Duration(milliseconds: 620), () {
        if (!mounted) return;
        setState(() => _revealed = true);
        _controller.forward();
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _confetti.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_revealed) return const SizedBox.shrink();

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final raw = _controller.value;
        final fade = Curves.easeOutCubic.transform(raw);
        final content = Curves.easeOutCubic.transform(
          const Interval(0.12, 1, curve: Curves.easeOutCubic).transform(raw),
        );

        return Stack(
          fit: StackFit.expand,
          children: <Widget>[
            Opacity(
              opacity: fade,
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 8 * fade, sigmaY: 8 * fade),
                child: ColoredBox(
                  color: CorazonColors.greenDeep.withValues(alpha: 0.68 * fade),
                ),
              ),
            ),
            const ModalBarrier(dismissible: false, color: Colors.transparent),
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 430),
                    child: Opacity(
                      opacity: content.clamp(0.0, 1.0),
                      child: Transform.translate(
                        offset: Offset(0, 26 * (1 - content)),
                        child: Transform.scale(
                          scale: 0.94 + 0.06 * content,
                          child: _ResultCard(
                            level: widget.level,
                            result: widget.result,
                            accent: widget.accent,
                            nextTitle: widget.nextTitle,
                            reduceMotion: widget.reduceMotion,
                            onPrimaryAction: widget.onPrimaryAction,
                            onReplay: widget.onReplay,
                            onLevels: widget.onLevels,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (!widget.reduceMotion)
              Positioned.fill(
                child: Opacity(
                  opacity: content.clamp(0.0, 1.0),
                  child: IgnorePointer(
                    child: CustomPaint(
                      key: const ValueKey<String>('result-confetti'),
                      painter: _ConfettiPainter(_confetti),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Papelillos de feria que caen suavemente alrededor de la celebración.
class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.animation) : super(repaint: animation);

  final Animation<double> animation;

  static const List<Color> _colors = <Color>[
    CorazonColors.red,
    CorazonColors.gold,
    CorazonColors.green,
    CorazonColors.river,
    CorazonColors.orange,
    CorazonColors.cream,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final t = animation.value;
    final unit = (size.shortestSide * 0.009).clamp(3.5, 8.5).toDouble();
    for (var i = 0; i < 32; i++) {
      final baseX = ((i * 47 + 13) % 100) / 100;
      final speed = 0.65 + ((i * 53) % 47) / 100;
      final phase = (i * 0.137) % 1.0;
      final fall = (t * speed + phase) % 1.0;
      final fade = math.min(1.0, math.min(fall / 0.06, (1 - fall) / 0.06));
      if (fade <= 0) continue;
      final sway = math.sin(fall * math.pi * 6 + i * 1.7) * size.width * 0.032;
      final x = size.width * baseX + sway;
      final y = size.height * (-0.08 + 1.2 * fall);
      final rotation = fall * math.pi * 4 + i * 0.9;
      final paint = Paint()
        ..color = _colors[i % _colors.length].withValues(alpha: 0.78 * fade);

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(rotation);
      switch (i % 3) {
        case 0:
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(
                center: Offset.zero,
                width: unit * 0.72,
                height: unit * 1.65,
              ),
              Radius.circular(unit * 0.18),
            ),
            paint,
          );
        case 1:
          canvas.drawPath(
            Path()
              ..moveTo(0, -unit * 0.92)
              ..lineTo(unit * 0.78, unit * 0.62)
              ..lineTo(-unit * 0.78, unit * 0.62)
              ..close(),
            paint,
          );
        default:
          canvas.drawCircle(Offset.zero, unit * 0.56, paint);
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) =>
      oldDelegate.animation != animation;
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({
    required this.level,
    required this.result,
    required this.accent,
    required this.nextTitle,
    required this.reduceMotion,
    required this.onPrimaryAction,
    required this.onReplay,
    required this.onLevels,
  });

  final Level level;
  final LevelResult result;
  final Color accent;
  final String? nextTitle;
  final bool reduceMotion;
  final VoidCallback onPrimaryAction;
  final VoidCallback onReplay;
  final VoidCallback onLevels;

  bool get _isFinal => nextTitle == null;

  String get _badge => _isFinal ? 'CORAZÓN DEL VALLE' : 'RINCÓN ENCENDIDO';

  String get _title {
    if (_isFinal) return 'El Valle está encendido';
    return switch (result.stars) {
      3 => '¡Corazón encendido!',
      2 => 'La noche se alegra',
      _ => 'Los faroles despiertan',
    };
  }

  String get _message {
    if (_isFinal) {
      return result.stars == 3
          ? 'Has recorrido los 24 rincones de Tuluá sin un solo titubeo. El corazón del Valle brilla gracias a ti.'
          : 'Has recorrido los 24 rincones de Tuluá. El corazón del Valle ya late; vuelve cuando quieras a pulir las estrellas que falten.';
    }
    return switch (result.stars) {
      3 => 'Cada pieza en su sitio. Un rincón impecable, sin pistas y cerca del par.',
      2 => 'Los faroles brillan. Con menos giros y sin pistas alcanzarás las tres estrellas.',
      _ => 'La luz encontró su camino. Respira, vuelve a intentarlo y afina este rincón.',
    };
  }

  @override
  Widget build(BuildContext context) {
    final hintsLabel = result.hintsUsed == 0
        ? 'Sin pistas'
        : result.hintsUsed == 1
        ? '1 pista'
        : '${result.hintsUsed} pistas';

    return PaperPanel(
      blur: true,
      borderRadius: 30,
      padding: const EdgeInsets.fromLTRB(22, 26, 22, 20),
      borderColor: CorazonColors.gold.withValues(alpha: 0.55),
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: <Color>[
          Color(0xFF2A6150),
          Color(0xFF163F34),
          Color(0xFF0B261F),
        ],
      ),
      boxShadow: <BoxShadow>[
        BoxShadow(
          color: accent.withValues(alpha: 0.24),
          blurRadius: 70,
          spreadRadius: 4,
        ),
        BoxShadow(
          color: CorazonColors.boardDeep.withValues(alpha: 0.55),
          blurRadius: 48,
          offset: const Offset(0, 24),
        ),
      ],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: CorazonColors.gold.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: CorazonColors.gold.withValues(alpha: 0.45),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  const Icon(
                    Icons.auto_awesome_rounded,
                    size: 13,
                    color: CorazonColors.goldLight,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    _badge,
                    style: AppTypography.labelSmall.copyWith(
                      color: CorazonColors.goldLight,
                      fontSize: 10,
                      letterSpacing: 1.35,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          StarRatingView(
            stars: result.stars,
            size: 46,
            gap: 8,
            animateOnAppear: !reduceMotion,
            onDark: true,
          ),
          const SizedBox(height: 14),
          Text(
            _title,
            textAlign: TextAlign.center,
            style: AppTypography.headlineLarge.copyWith(
              color: CorazonColors.cream,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _message,
            textAlign: TextAlign.center,
            style: AppTypography.bodyMedium.copyWith(
              color: CorazonColors.cream.withValues(alpha: 0.82),
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
            decoration: BoxDecoration(
              color: CorazonColors.cream.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: CorazonColors.cream.withValues(alpha: 0.16),
              ),
            ),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: _ResultMetric(
                    label: 'Movimientos',
                    value: '${result.moves}',
                    detail: 'Par ${level.parMoves}',
                  ),
                ),
                Container(
                  width: 1,
                  height: 38,
                  color: CorazonColors.cream.withValues(alpha: 0.16),
                ),
                Expanded(
                  child: _ResultMetric(
                    label: 'Tiempo',
                    value: formatDuration(result.elapsedSeconds),
                    detail: hintsLabel,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          CorazonButton(
            label: _isFinal ? 'Volver al inicio' : 'Siguiente rincón',
            icon: _isFinal ? Icons.home_rounded : Icons.arrow_forward_rounded,
            variant: CorazonButtonVariant.gold,
            expand: true,
            onPressed: onPrimaryAction,
          ),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              Expanded(
                child: CorazonButton(
                  label: 'Repetir',
                  icon: Icons.replay_rounded,
                  variant: CorazonButtonVariant.glass,
                  compact: true,
                  expand: true,
                  onPressed: onReplay,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: CorazonButton(
                  label: 'Rincones',
                  icon: Icons.grid_view_rounded,
                  variant: CorazonButtonVariant.glass,
                  compact: true,
                  expand: true,
                  onPressed: onLevels,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            _isFinal
                ? 'Corazón de Luz · Tuluá, Valle del Cauca'
                : 'Siguiente parada: $nextTitle',
            textAlign: TextAlign.center,
            style: AppTypography.bodySmall.copyWith(
              color: CorazonColors.cream.withValues(alpha: 0.58),
            ),
          ),
        ],
      ),
    );
  }
}

class _ResultMetric extends StatelessWidget {
  const _ResultMetric({
    required this.label,
    required this.value,
    required this.detail,
  });

  final String label;
  final String value;
  final String detail;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          label.toUpperCase(),
          style: AppTypography.labelSmall.copyWith(
            fontSize: 9.5,
            letterSpacing: 1.2,
            color: CorazonColors.cream.withValues(alpha: 0.6),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontFamily: 'Manrope',
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: CorazonColors.cream,
            height: 1.1,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          detail,
          style: AppTypography.bodySmall.copyWith(
            fontSize: 11.5,
            color: CorazonColors.cream.withValues(alpha: 0.65),
          ),
        ),
      ],
    );
  }
}
