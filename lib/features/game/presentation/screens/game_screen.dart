import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart' show HapticFeedback;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/navigation/corazon_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/paper_panel.dart';
import '../../../../core/widgets/corazon_button.dart';
import '../../../../core/widgets/corazon_dialog.dart';
import '../../../home/presentation/widgets/how_to_play_dialog.dart';
import '../../../levels/presentation/screens/level_map_screen.dart';
import '../../../settings/application/settings_controller.dart';
import '../../application/campaign_controller.dart';
import '../../application/game_controller.dart';
import '../../data/level_catalog.dart';
import '../../domain/entities/level.dart';
import '../../domain/repositories/game_repository.dart';
import '../widgets/game_board.dart';
import '../widgets/game_hud.dart';
import '../widgets/game_result_overlay.dart';

/// Pantalla de juego. Crea un [GameController] propio para el nivel recibido.
class GameScreen extends StatelessWidget {
  const GameScreen({super.key, required this.level});

  final Level level;

  @override
  Widget build(BuildContext context) {
    final repository = context.read<GameRepository>();
    final campaign = context.read<CampaignController>();

    return ChangeNotifierProvider<GameController>(
      key: ValueKey<int>(level.id),
      create: (providerContext) {
        final controller = GameController(
          level: level,
          repository: repository,
          onSolved: (result) {
            if (context.read<SettingsController>().hapticsEnabled) {
              HapticFeedback.mediumImpact();
            }
            unawaited(campaign.completeLevel(result));
          },
        );
        unawaited(controller.initialize());
        return controller;
      },
      child: _GameView(level: level),
    );
  }
}

class _GameView extends StatefulWidget {
  const _GameView({required this.level});

  final Level level;

  @override
  State<_GameView> createState() => _GameViewState();
}

class _GameViewState extends State<_GameView> with WidgetsBindingObserver {
  Timer? _clock;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _clock = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      context.read<GameController>().tickSecond();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!mounted) return;
    final controller = context.read<GameController>();
    if (state == AppLifecycleState.resumed) {
      controller.resume();
    } else if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.paused) {
      controller.pause();
    }
  }

  @override
  void dispose() {
    _clock?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hapticsEnabled = context.select<SettingsController, bool>(
      (settings) => settings.hapticsEnabled,
    );
    final ambientMotion = context.select<SettingsController, bool>(
      (settings) => settings.ambientMotion,
    );
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final motionEnabled = ambientMotion && !reduceMotion;
    final level = widget.level;
    final accent = ValleAccents.forChapter(level.chapter);
    final chapter = LevelCatalog
        .chapters[level.chapter.clamp(0, LevelCatalog.chapters.length - 1)];

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Consumer<GameController>(
          builder: (context, game, child) {
            if (!game.isReady) {
              return _GameLoading(accent: accent);
            }

            final nextLevel = LevelCatalog.nextOf(level.id);
            final result = game.lastResult;

            return Stack(
              fit: StackFit.expand,
              children: <Widget>[
                IgnorePointer(
                  ignoring: game.isSolved,
                  child: ExcludeFocus(
                    excluding: game.isSolved,
                    child: LayoutBuilder(
                      builder: (context, viewport) {
                        final minHeight = math.max(
                          0.0,
                          viewport.maxHeight - 30.0,
                        );
                        return SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(20, 8, 20, 22),
                          child: ConstrainedBox(
                            constraints: BoxConstraints(minHeight: minHeight),
                            child: Center(
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 600,
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: <Widget>[
                                    _GameHeader(
                                      level: level,
                                      chapter: chapter,
                                      accent: accent,
                                    ),
                                    const SizedBox(height: 16),
                                    GameHud(
                                      moves: game.moves,
                                      parMoves: game.parMoves,
                                      hintsRemaining: game.hintsRemaining,
                                      elapsedListenable: game.elapsedListenable,
                                      accent: accent,
                                    ),
                                    const SizedBox(height: 16),
                                    GameBoard(
                                      level: level,
                                      tiles: game.tiles,
                                      turns: game.turns,
                                      flow: game.flow,
                                      accent: accent,
                                      motionEnabled: motionEnabled,
                                      boardEpoch: game.boardEpoch,
                                      hintedTileIndex: game.hintedTileIndex,
                                      hintSequence: game.hintSequence,
                                      canRotateAt: game.canRotateAt,
                                      onRotate: (index) {
                                        if (hapticsEnabled) {
                                          HapticFeedback.selectionClick();
                                        }
                                        game.rotateAt(index);
                                      },
                                    ),
                                    const SizedBox(height: 12),
                                    _BoardHint(level: level, accent: accent),
                                    const SizedBox(height: 14),
                                    _ControlsBar(
                                      game: game,
                                      accent: accent,
                                      onUndo: () {
                                        if (hapticsEnabled) {
                                          HapticFeedback.selectionClick();
                                        }
                                        game.undo();
                                      },
                                      onHint: () {
                                        if (hapticsEnabled) {
                                          HapticFeedback.selectionClick();
                                        }
                                        game.requestHint();
                                      },
                                      onRestart: () => _restart(
                                        context,
                                        game,
                                        hapticsEnabled,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                if (game.isSolved && result != null)
                  Positioned.fill(
                    child: GameResultOverlay(
                      level: level,
                      result: result,
                      accent: accent,
                      nextTitle: nextLevel?.title,
                      reduceMotion: reduceMotion,
                      onPrimaryAction: () => _primaryAction(context, nextLevel),
                      onReplay: () {
                        if (hapticsEnabled) {
                          HapticFeedback.selectionClick();
                        }
                        game.restart();
                      },
                      onLevels: () => _goToLevels(context),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _restart(
    BuildContext context,
    GameController game,
    bool hapticsEnabled,
  ) async {
    if (game.moves == 0) {
      game.restart();
      return;
    }
    final restart = await showCorazonDialog<bool>(
      context,
      child: _RestartConfirmContent(
        levelTitle: widget.level.title,
        onKeepPlaying: () => Navigator.of(context).pop(false),
        onRestart: () => Navigator.of(context).pop(true),
      ),
    );
    if (restart == true) {
      if (hapticsEnabled) HapticFeedback.selectionClick();
      game.restart();
    }
  }

  void _primaryAction(BuildContext context, Level? nextLevel) {
    final navigator = Navigator.of(context);
    if (nextLevel == null) {
      navigator.popUntil((route) => route.isFirst);
      return;
    }
    navigator.pushReplacement(
      corazonRoute<void>(builder: (_) => GameScreen(level: nextLevel)),
    );
  }

  void _goToLevels(BuildContext context) {
    Navigator.of(context).pushAndRemoveUntil(
      corazonRoute<void>(builder: (_) => const LevelMapScreen()),
      (route) => route.isFirst,
    );
  }
}

class _GameHeader extends StatelessWidget {
  const _GameHeader({
    required this.level,
    required this.chapter,
    required this.accent,
  });

  final Level level;
  final LevelChapter chapter;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final accentInk = ValleAccents.inkFor(accent);
    return Row(
      children: <Widget>[
        CorazonIconButton(
          icon: Icons.arrow_back_rounded,
          tooltip: 'Volver',
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: accent,
                      shape: BoxShape.circle,
                      boxShadow: <BoxShadow>[
                        BoxShadow(
                          color: accent.withValues(alpha: 0.7),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '${chapter.kicker.toUpperCase()} · ${chapter.title.toUpperCase()}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.labelSmall.copyWith(
                        color: accentInk,
                        fontSize: 9.8,
                        letterSpacing: 1.25,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 3),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text.rich(
                  TextSpan(
                    children: <InlineSpan>[
                      TextSpan(
                        text: '${level.id.toString().padLeft(2, '0')} · ',
                        style: AppTypography.headlineSmall.copyWith(
                          color: accentInk,
                        ),
                      ),
                      TextSpan(text: level.title),
                    ],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.headlineSmall,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        CorazonIconButton(
          icon: Icons.help_outline_rounded,
          tooltip: 'Cómo jugar',
          onPressed: () => showHowToPlayDialog(context),
        ),
      ],
    );
  }
}

class _BoardHint extends StatelessWidget {
  const _BoardHint({required this.level, required this.accent});

  final Level level;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final text = level.id == 1
        ? 'Toca los conductos para girarlos y guía la luz del sol hasta cada farol.'
        : 'Toca un conducto para girarlo. El sol y los faroles no se mueven.';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: CorazonColors.paperLight.withValues(alpha: 0.78),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: CorazonColors.ink.withValues(alpha: 0.08)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(
              Icons.touch_app_rounded,
              size: 15,
              color: ValleAccents.inkFor(accent),
            ),
          ),
          const SizedBox(width: 7),
          Expanded(
            child: Text(
              text,
              style: AppTypography.bodySmall.copyWith(
                fontSize: 12.5,
                height: 1.4,
                color: CorazonColors.inkSoft.withValues(alpha: 0.92),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ControlsBar extends StatelessWidget {
  const _ControlsBar({
    required this.game,
    required this.accent,
    required this.onUndo,
    required this.onHint,
    required this.onRestart,
  });

  final GameController game;
  final Color accent;
  final VoidCallback onUndo;
  final VoidCallback onHint;
  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context) {
    final playing = game.status == GameStatus.playing;
    return PaperPanel(
      padding: const EdgeInsets.all(6),
      borderRadius: 22,
      child: Row(
        children: <Widget>[
          Expanded(
            child: _GameControl(
              icon: Icons.undo_rounded,
              label: 'Deshacer',
              tooltip: 'Deshacer el último giro',
              semanticLabel: 'Deshacer el último giro.',
              enabled: playing && game.canUndo,
              accent: accent,
              onTap: onUndo,
            ),
          ),
          const _ControlDivider(),
          Expanded(
            child: _GameControl(
              icon: Icons.lightbulb_rounded,
              label: 'Pista',
              tooltip: 'Pista: gira una pieza hacia la solución',
              semanticLabel: game.hintsRemaining == 1
                  ? 'Pista. Queda 1 pista.'
                  : 'Pista. Quedan ${game.hintsRemaining} pistas.',
              enabled: playing && game.canRequestHint,
              accent: accent,
              highlighted: true,
              badge: '${game.hintsRemaining}',
              onTap: onHint,
            ),
          ),
          const _ControlDivider(),
          Expanded(
            child: _GameControl(
              icon: Icons.restart_alt_rounded,
              label: 'Reiniciar',
              tooltip: 'Reiniciar este intento',
              semanticLabel: 'Reiniciar este intento.',
              enabled: playing,
              accent: accent,
              onTap: onRestart,
            ),
          ),
        ],
      ),
    );
  }
}

class _ControlDivider extends StatelessWidget {
  const _ControlDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 28,
      color: CorazonColors.ink.withValues(alpha: 0.1),
    );
  }
}

class _GameControl extends StatelessWidget {
  const _GameControl({
    required this.icon,
    required this.label,
    required this.tooltip,
    required this.semanticLabel,
    required this.enabled,
    required this.accent,
    required this.onTap,
    this.badge,
    this.highlighted = false,
  });

  final IconData icon;
  final String label;
  final String tooltip;
  final String semanticLabel;
  final bool enabled;
  final Color accent;
  final VoidCallback onTap;
  final String? badge;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final accentInk = ValleAccents.inkFor(accent);
    final iconColor = !enabled
        ? CorazonColors.inkMuted.withValues(alpha: 0.42)
        : highlighted
        ? accentInk
        : CorazonColors.ink;
    final labelColor = !enabled
        ? CorazonColors.inkMuted.withValues(alpha: 0.5)
        : highlighted
        ? CorazonColors.ink
        : CorazonColors.inkSoft;

    return Semantics(
      button: true,
      enabled: enabled,
      label: semanticLabel,
      onTap: enabled ? onTap : null,
      excludeSemantics: true,
      child: Tooltip(
        message: tooltip,
        excludeFromSemantics: true,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: enabled ? onTap : null,
            borderRadius: BorderRadius.circular(16),
            splashColor: accent.withValues(alpha: 0.14),
            highlightColor: CorazonColors.ink.withValues(alpha: 0.035),
            hoverColor: CorazonColors.ink.withValues(alpha: 0.045),
            focusColor: CorazonColors.ink.withValues(alpha: 0.055),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 4),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(icon, size: 19, color: iconColor),
                      if (badge != null) ...<Widget>[
                        const SizedBox(width: 5),
                        Container(
                          constraints: const BoxConstraints(minWidth: 20),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 1.5,
                          ),
                          decoration: BoxDecoration(
                            color: enabled
                                ? accent.withValues(alpha: 0.16)
                                : CorazonColors.ink.withValues(alpha: 0.05),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: enabled
                                  ? accent.withValues(alpha: 0.36)
                                  : CorazonColors.ink.withValues(alpha: 0.1),
                            ),
                          ),
                          child: Text(
                            badge!,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'Manrope',
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              height: 1.2,
                              color: enabled
                                  ? accentInk
                                  : CorazonColors.inkMuted.withValues(
                                      alpha: 0.5,
                                    ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      label,
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        height: 1.15,
                        color: labelColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RestartConfirmContent extends StatelessWidget {
  const _RestartConfirmContent({
    required this.levelTitle,
    required this.onKeepPlaying,
    required this.onRestart,
  });

  final String levelTitle;
  final VoidCallback onKeepPlaying;
  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: CorazonColors.green.withValues(alpha: 0.12),
            border: Border.all(
              color: CorazonColors.green.withValues(alpha: 0.3),
            ),
          ),
          child: const Icon(
            Icons.restart_alt_rounded,
            color: CorazonColors.green,
            size: 26,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          '¿Reiniciar este rincón?',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 8),
        Text(
          '«$levelTitle» volverá a su posición inicial. Perderás los movimientos, el tiempo y las pistas de este intento; tu recorrido por Tuluá no cambia.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium!
              .copyWith(color: CorazonColors.inkSoft),
        ),
        const SizedBox(height: 22),
        Row(
          children: <Widget>[
            Expanded(
              child: CorazonButton(
                label: 'Seguir jugando',
                variant: CorazonButtonVariant.glass,
                compact: true,
                expand: true,
                onPressed: onKeepPlaying,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: CorazonButton(
                label: 'Reiniciar',
                icon: Icons.restart_alt_rounded,
                compact: true,
                expand: true,
                onPressed: onRestart,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _GameLoading extends StatelessWidget {
  const _GameLoading({required this.accent});

  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          SizedBox(
            width: 34,
            height: 34,
            child: CircularProgressIndicator(
              strokeWidth: 2.4,
              color: ValleAccents.inkFor(accent),
              backgroundColor: CorazonColors.ink.withValues(alpha: 0.1),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Encendiendo luces…',
            style: Theme.of(context).textTheme.bodyMedium!
                .copyWith(color: CorazonColors.inkSoft),
          ),
        ],
      ),
    );
  }
}
