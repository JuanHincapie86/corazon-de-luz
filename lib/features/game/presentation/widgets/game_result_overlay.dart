import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/glass_panel.dart';
import '../../../../core/widgets/lumen_button.dart';
import '../../../../core/widgets/star_rating_view.dart';
import '../../domain/entities/level.dart';
import '../../domain/entities/level_result.dart';

/// Celebración a pantalla completa al resolver un nivel.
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
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _revealed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 720),
      value: 0,
    );
    if (widget.reduceMotion) {
      _controller.value = 1;
      _revealed = true;
    } else {
      // Dejamos un instante para contemplar el tablero recién iluminado.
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
                filter: ImageFilter.blur(sigmaX: 9 * fade, sigmaY: 9 * fade),
                child: ColoredBox(
                  color: LumenColors.night.withValues(alpha: 0.6 * fade),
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
          ],
        );
      },
    );
  }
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

  String get _badge {
    if (_isFinal) return 'CAMPAÑA COMPLETADA';
    return 'CONSTELACIÓN COMPLETADA';
  }

  String get _title {
    if (_isFinal) return 'El cielo está encendido';
    return switch (result.stars) {
      3 => 'Luz perfecta',
      2 => 'La noche brilla',
      _ => 'Los faroles despiertan',
    };
  }

  String get _message {
    if (_isFinal) {
      return result.stars == 3
          ? 'Has completado las 24 constelaciones de Lumen sin un solo titubeo. El corazón del cielo brilla gracias a ti.'
          : 'Has completado las 24 constelaciones de Lumen. El corazón del cielo ya brilla; vuelve cuando quieras a pulir las estrellas que falten.';
    }
    return switch (result.stars) {
      3 => 'Cada pieza en su sitio. Una constelación impecable, sin pistas y cerca del par.',
      2 => 'Los faroles brillan. Con menos giros y sin pistas alcanzarás las tres estrellas.',
      _ => 'La luz encontró su camino. Respira, vuelve a intentarlo y afina la constelación.',
    };
  }

  @override
  Widget build(BuildContext context) {
    final hintsLabel = result.hintsUsed == 0
        ? 'Sin pistas'
        : result.hintsUsed == 1
        ? '1 pista'
        : '${result.hintsUsed} pistas';

    return GlassPanel(
      blur: true,
      borderRadius: 30,
      padding: const EdgeInsets.fromLTRB(22, 26, 22, 20),
      borderColor: accent.withValues(alpha: 0.32),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: <Color>[
          Color.lerp(const Color(0xFF1A234D), accent, 0.14)!,
          const Color(0xFF121834),
          Color.lerp(const Color(0xFF1B153F), LumenColors.iris, 0.1)!,
        ],
      ),
      boxShadow: <BoxShadow>[
        BoxShadow(
          color: accent.withValues(alpha: 0.22),
          blurRadius: 70,
          spreadRadius: 4,
        ),
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.5),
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
                color: accent.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: accent.withValues(alpha: 0.32)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(Icons.auto_awesome_rounded, size: 13, color: accent),
                  const SizedBox(width: 6),
                  Text(
                    _badge,
                    style: AppTypography.labelSmall.copyWith(
                      color: accent,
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
          ),
          const SizedBox(height: 14),
          Text(
            _title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineLarge,
          ),
          const SizedBox(height: 8),
          Text(
            _message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium!
                .copyWith(color: LumenColors.textSecondary),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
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
                  color: Colors.white.withValues(alpha: 0.09),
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
          LumenButton(
            label: _isFinal ? 'Volver al inicio' : 'Siguiente constelación',
            icon: _isFinal ? Icons.home_rounded : Icons.arrow_forward_rounded,
            variant: LumenButtonVariant.gold,
            expand: true,
            onPressed: onPrimaryAction,
          ),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              Expanded(
                child: LumenButton(
                  label: 'Repetir',
                  icon: Icons.replay_rounded,
                  variant: LumenButtonVariant.glass,
                  compact: true,
                  expand: true,
                  onPressed: onReplay,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: LumenButton(
                  label: 'Niveles',
                  icon: Icons.grid_view_rounded,
                  variant: LumenButtonVariant.glass,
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
                ? 'Lumen · 24 constelaciones encendidas'
                : 'Siguiente parada: $nextTitle',
            textAlign: TextAlign.center,
            style: AppTypography.bodySmall.copyWith(
              color: LumenColors.textMuted,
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
            color: LumenColors.textMuted,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontFamily: 'Outfit',
            fontSize: 22,
            fontWeight: FontWeight.w600,
            color: LumenColors.textPrimary,
            height: 1.1,
          ),
        ),
        const SizedBox(height: 2),
        Text(detail, style: AppTypography.bodySmall.copyWith(fontSize: 11.5)),
      ],
    );
  }
}
