import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/paper_panel.dart';

/// Marcador superior de la partida: movimientos, par, pistas y tiempo, sobre
/// una tarjeta de papel crema.
class GameHud extends StatelessWidget {
  const GameHud({
    super.key,
    required this.moves,
    required this.parMoves,
    required this.hintsRemaining,
    required this.elapsedListenable,
    required this.accent,
  });

  final int moves;
  final int parMoves;
  final int hintsRemaining;
  final ValueListenable<int> elapsedListenable;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final accentInk = ValleAccents.inkFor(accent);
    return PaperPanel(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 13),
      borderRadius: 22,
      child: Row(
        children: <Widget>[
          Expanded(
            child: _HudCell(
              icon: Icons.touch_app_rounded,
              label: 'Movimientos',
              value: '$moves',
              accent: accentInk,
              semanticLabel: 'Movimientos: $moves. Par del nivel: $parMoves.',
            ),
          ),
          const _HudDivider(),
          Expanded(
            child: _HudCell(
              icon: Icons.flag_rounded,
              label: 'Par',
              value: '$parMoves',
              accent: CorazonColors.green,
              semanticLabel: 'Par del nivel: $parMoves movimientos.',
            ),
          ),
          const _HudDivider(),
          Expanded(
            child: _HudCell(
              icon: Icons.lightbulb_rounded,
              label: 'Pistas',
              value: '$hintsRemaining',
              accent: CorazonColors.red,
              dimmed: hintsRemaining == 0,
              semanticLabel: 'Pistas restantes: $hintsRemaining.',
            ),
          ),
          const _HudDivider(),
          Expanded(
            child: ValueListenableBuilder<int>(
              valueListenable: elapsedListenable,
              builder: (context, seconds, child) {
                return _HudCell(
                  icon: Icons.schedule_rounded,
                  label: 'Tiempo',
                  value: formatDuration(seconds),
                  accent: CorazonColors.riverDeep,
                  tabular: true,
                  semanticLabel:
                      'Tiempo transcurrido: ${formatDuration(seconds)}.',
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _HudDivider extends StatelessWidget {
  const _HudDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 34,
      color: CorazonColors.ink.withValues(alpha: 0.1),
    );
  }
}

class _HudCell extends StatelessWidget {
  const _HudCell({
    required this.icon,
    required this.label,
    required this.value,
    required this.accent,
    required this.semanticLabel,
    this.dimmed = false,
    this.tabular = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color accent;
  final String semanticLabel;
  final bool dimmed;
  final bool tabular;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: semanticLabel,
      child: ExcludeSemantics(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(
                    icon,
                    size: 12,
                    color: accent.withValues(alpha: dimmed ? 0.35 : 0.95),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    label.toUpperCase(),
                    style: AppTypography.labelSmall.copyWith(
                      fontSize: 9.5,
                      letterSpacing: 1.05,
                      color: CorazonColors.inkMuted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 5),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                  height: 1.05,
                  color: dimmed ? CorazonColors.inkMuted : CorazonColors.ink,
                  fontFeatures: tabular
                      ? const <FontFeature>[FontFeature.tabularFigures()]
                      : null,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
