import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/navigation/lumen_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_panel.dart';
import '../../../../core/widgets/hero_lantern.dart';
import '../../../../core/widgets/brand_mark.dart';
import '../../../../core/widgets/lumen_button.dart';
import '../../../game/application/campaign_controller.dart';
import '../../../game/data/level_catalog.dart';
import '../../../game/domain/entities/level.dart';
import '../../../game/presentation/screens/game_screen.dart';
import '../../../levels/presentation/screens/level_map_screen.dart';
import '../../../settings/application/settings_controller.dart';
import '../widgets/how_to_play_dialog.dart';
import '../widgets/settings_dialog.dart';

/// Portada de Lumen. Presenta la promesa del juego y el siguiente destello por
/// encender, con animaciones de entrada escalonadas.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _intro;
  bool _motionChecked = false;

  @override
  void initState() {
    super.initState();
    _intro = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..forward();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_motionChecked) return;
    _motionChecked = true;
    if (MediaQuery.of(context).disableAnimations) {
      _intro.value = 1;
    }
  }

  @override
  void dispose() {
    _intro.dispose();
    super.dispose();
  }

  void _openGame(Level level) {
    Navigator.of(context)
        .push(lumenRoute<void>(builder: (_) => GameScreen(level: level)));
  }

  void _openLevels() {
    Navigator.of(context)
        .push(lumenRoute<void>(builder: (_) => const LevelMapScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final campaign = context.watch<CampaignController>();
    final settings = context.watch<SettingsController>();
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final motionEnabled = settings.ambientMotion && !reduceMotion;

    final nextLevel = campaign.continueLevel;
    final chapter = nextLevel == null
        ? null
        : LevelCatalog.chapters[nextLevel.chapter.clamp(
            0,
            LevelCatalog.chapters.length - 1,
          )];
    final accent = nextLevel == null
        ? LumenColors.gold
        : LumenAccents.forChapter(nextLevel.chapter);

    var litBulbs = 0;
    for (final level in campaign.levels) {
      if (campaign.isCompleted(level.id)) litBulbs += level.bulbCount;
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 980;
            final horizontal = wide ? 44.0 : 22.0;
            final heroSize = wide
                ? math.min(410.0, constraints.maxHeight * 0.52)
                : constraints.maxWidth < 380
                ? 228.0
                : 272.0;
            final titleSize = wide
                ? 64.0
                : (constraints.maxWidth < 380 ? 43.0 : 48.0);

            final hero = _Reveal(
              animation: _intro,
              begin: 0.0,
              end: 0.65,
              offset: const Offset(0, 0.05),
              child: HeroLantern(
                size: heroSize,
                accent: accent,
                motionEnabled: motionEnabled,
              ),
            );

            final copy = _Reveal(
              animation: _intro,
              begin: 0.12,
              end: 0.72,
              offset: const Offset(0, 0.04),
              child: _HeroCopy(
                centered: !wide,
                titleSize: titleSize,
                accent: accent,
              ),
            );

            final continueCard = _Reveal(
              animation: _intro,
              begin: 0.24,
              end: 0.86,
              offset: const Offset(0, 0.05),
              child: campaign.isLoading
                  ? const _ContinueCardLoading()
                  : _ContinueCard(
                      campaign: campaign,
                      nextLevel: nextLevel,
                      chapter: chapter,
                      accent: accent,
                      onPlay: nextLevel == null
                          ? _openLevels
                          : () => _openGame(nextLevel),
                      onExplore: _openLevels,
                    ),
            );

            final stats = _Reveal(
              animation: _intro,
              begin: 0.4,
              end: 1.0,
              offset: const Offset(0, 0.05),
              child: _StatsRow(campaign: campaign, litBulbs: litBulbs),
            );

            final Widget body = wide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: <Widget>[
                      Expanded(
                        flex: 6,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Align(alignment: Alignment.center, child: hero),
                            const SizedBox(height: 4),
                            copy,
                          ],
                        ),
                      ),
                      const SizedBox(width: 40),
                      Expanded(
                        flex: 5,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            continueCard,
                            const SizedBox(height: 16),
                            stats,
                          ],
                        ),
                      ),
                    ],
                  )
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      hero,
                      const SizedBox(height: 2),
                      copy,
                      const SizedBox(height: 22),
                      continueCard,
                      const SizedBox(height: 14),
                      stats,
                    ],
                  );

            return Column(
              children: <Widget>[
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    horizontal,
                    8,
                    horizontal - 6,
                    2,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1120),
                      child: _HomeHeader(
                        onHelp: () => showHowToPlayDialog(context),
                        onSettings: () => showSettingsDialog(context),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, viewport) {
                      final top = wide ? 6.0 : 0.0;
                      const bottom = 30.0;
                      final minHeight = math.max(
                        0.0,
                        viewport.maxHeight - top - bottom,
                      );
                      return SingleChildScrollView(
                        padding: EdgeInsets.fromLTRB(
                          horizontal,
                          top,
                          horizontal,
                          bottom,
                        ),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(minHeight: minHeight),
                          child: Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 1120),
                              child: body,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader({required this.onHelp, required this.onSettings});

  final VoidCallback onHelp;
  final VoidCallback onSettings;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        const LumenLogo(fontSize: 17),
        const Spacer(),
        LumenIconButton(
          icon: Icons.help_outline_rounded,
          tooltip: 'Cómo jugar',
          onPressed: onHelp,
        ),
        const SizedBox(width: 8),
        LumenIconButton(
          icon: Icons.tune_rounded,
          tooltip: 'Ajustes',
          onPressed: onSettings,
        ),
      ],
    );
  }
}

class _HeroCopy extends StatelessWidget {
  const _HeroCopy({
    required this.centered,
    required this.titleSize,
    required this.accent,
  });

  final bool centered;
  final double titleSize;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final titleStyle = textTheme.displayLarge!.copyWith(
      fontSize: titleSize,
      height: 0.98,
      letterSpacing: titleSize * -0.032,
    );

    return Column(
      crossAxisAlignment: centered
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: 20,
              height: 1.2,
              color: accent.withValues(alpha: 0.75),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                'UN PUZZLE DE LUZ Y SILENCIO',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.labelSmall.copyWith(
                  color: accent,
                  fontSize: 10,
                  letterSpacing: 1.7,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Column(
          crossAxisAlignment: centered
              ? CrossAxisAlignment.center
              : CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'Teje luz',
              textAlign: centered ? TextAlign.center : TextAlign.left,
              style: titleStyle,
            ),
            ShaderMask(
              blendMode: BlendMode.srcIn,
              shaderCallback: (bounds) {
                return const LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: <Color>[
                    Color(0xFFFFE0A6),
                    LumenColors.rose,
                    LumenColors.iris,
                    LumenColors.aqua,
                  ],
                  stops: <double>[0, 0.34, 0.68, 1],
                ).createShader(bounds);
              },
              child: Text(
                'en la noche.',
                textAlign: centered ? TextAlign.center : TextAlign.left,
                style: titleStyle.copyWith(color: Colors.white),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 470),
          child: Text(
            'Un puzzle tranquilo de circuitos de luz. Gira las piezas, conecta la fuente con cada farol y mira cómo despierta la constelación.',
            textAlign: centered ? TextAlign.center : TextAlign.left,
            style: textTheme.bodyLarge!.copyWith(
              fontSize: 15.5,
              height: 1.6,
              color: LumenColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}

class _ContinueCard extends StatelessWidget {
  const _ContinueCard({
    required this.campaign,
    required this.nextLevel,
    required this.chapter,
    required this.accent,
    required this.onPlay,
    required this.onExplore,
  });

  final CampaignController campaign;
  final Level? nextLevel;
  final LevelChapter? chapter;
  final Color accent;
  final VoidCallback onPlay;
  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isComplete = nextLevel == null;
    final completed = campaign.completedCount;
    final total = campaign.totalLevels;
    final progress = total == 0 ? 0.0 : completed / total;
    final started = completed > 0;

    final message = isComplete
        ? 'Has iluminado las 24 constelaciones. El cielo es tuyo; vuelve a cualquier rincón para pulir tus estrellas.'
        : !started
        ? 'Todo cielo empieza con una chispa. Gira la primera pieza y sigue la luz.'
        : 'La noche te espera donde la dejaste. Una constelación más cerca del corazón del cielo.';

    final badgeText = isComplete ? 'CAMINO COMPLETADO' : 'SIGUIENTE DESTELLO';
    final badgeIcon = isComplete
        ? Icons.auto_awesome_rounded
        : Icons.bolt_rounded;

    return GlassPanel(
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 18),
      borderRadius: 28,
      borderColor: accent.withValues(alpha: 0.24),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: <Color>[
          Color.lerp(const Color(0xFF1A244C), accent, 0.12)!,
          const Color(0xFF121935),
          Color.lerp(const Color(0xFF1B1541), LumenColors.iris, 0.1)!,
        ],
      ),
      boxShadow: <BoxShadow>[
        BoxShadow(
          color: accent.withValues(alpha: 0.1),
          blurRadius: 54,
          spreadRadius: 2,
        ),
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.32),
          blurRadius: 36,
          offset: const Offset(0, 18),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: accent.withValues(alpha: 0.3)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(badgeIcon, size: 13, color: accent),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            badgeText,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.labelSmall.copyWith(
                              color: accent,
                              fontSize: 9.8,
                              letterSpacing: 1.25,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              if (nextLevel != null)
                Text(
                  'NIVEL ${nextLevel!.id.toString().padLeft(2, '0')}',
                  style: AppTypography.labelSmall.copyWith(
                    fontSize: 10,
                    letterSpacing: 1.4,
                    color: LumenColors.textMuted.withValues(alpha: 0.9),
                  ),
                )
              else
                Icon(
                  Icons.favorite_rounded,
                  size: 16,
                  color: LumenColors.gold.withValues(alpha: 0.9),
                ),
            ],
          ),
          const SizedBox(height: 16),
          if (chapter != null) ...<Widget>[
            Text(
              '${chapter!.kicker.toUpperCase()} · ${chapter!.title.toUpperCase()}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.labelSmall.copyWith(
                color: accent.withValues(alpha: 0.92),
                fontSize: 10,
                letterSpacing: 1.35,
              ),
            ),
            const SizedBox(height: 6),
          ],
          Text(
            nextLevel?.title ?? 'El cielo está encendido',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: textTheme.headlineLarge!.copyWith(fontSize: 27),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            style: textTheme.bodyMedium!.copyWith(
              fontSize: 13.5,
              height: 1.5,
              color: LumenColors.textSecondary,
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  'Progreso del viaje',
                  style: textTheme.bodySmall!.copyWith(fontSize: 12),
                ),
              ),
              Text(
                '$completed / $total',
                style: AppTypography.labelMedium.copyWith(
                  color: LumenColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _ProgressBar(value: progress, accent: accent),
          const SizedBox(height: 18),
          LumenButton(
            label: isComplete
                ? 'Explorar constelaciones'
                : (started ? 'Continuar' : 'Comenzar'),
            icon: isComplete
                ? Icons.grid_view_rounded
                : Icons.play_arrow_rounded,
            expand: true,
            onPressed: onPlay,
          ),
          if (!isComplete) ...<Widget>[
            const SizedBox(height: 4),
            Center(
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: onExplore,
                  borderRadius: BorderRadius.circular(12),
                  splashColor: accent.withValues(alpha: 0.1),
                  hoverColor: Colors.white.withValues(alpha: 0.045),
                  focusColor: Colors.white.withValues(alpha: 0.06),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 9,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        const Icon(
                          Icons.grid_view_rounded,
                          size: 15,
                          color: LumenColors.textSecondary,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            'Explorar las 24 constelaciones',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: 'Outfit',
                              fontSize: 12.5,
                              fontWeight: FontWeight.w500,
                              color: LumenColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.value, required this.accent});

  final double value;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final target = value.clamp(0.0, 1.0);
    return Semantics(
      label: 'Progreso del viaje: ${(target * 100).round()} por ciento',
      child: ExcludeSemantics(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: SizedBox(
            height: 8,
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
                    ColoredBox(color: Colors.white.withValues(alpha: 0.07)),
                    TweenAnimationBuilder<double>(
                      tween: Tween<double>(begin: 0, end: target),
                      duration: const Duration(milliseconds: 900),
                      curve: Curves.easeOutCubic,
                      builder: (context, animated, child) {
                        return Align(
                          alignment: Alignment.centerLeft,
                          child: Container(
                            width: constraints.maxWidth * animated,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(99),
                              gradient: LinearGradient(
                                colors: <Color>[
                                  accent,
                                  LumenAccents.lighten(accent, 0.38),
                                ],
                              ),
                              boxShadow: <BoxShadow>[
                                BoxShadow(
                                  color: accent.withValues(alpha: 0.5),
                                  blurRadius: 10,
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.campaign, required this.litBulbs});

  final CampaignController campaign;
  final int litBulbs;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: _StoryStat(
            icon: Icons.star_rounded,
            iconColor: LumenColors.gold,
            value: '${campaign.totalStars}/${campaign.totalPossibleStars}',
            label: 'Estrellas',
            semanticLabel:
                '${campaign.totalStars} de ${campaign.totalPossibleStars} estrellas.',
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _StoryStat(
            icon: Icons.auto_awesome_rounded,
            iconColor: LumenColors.aqua,
            value: '${campaign.completedCount}/${campaign.totalLevels}',
            label: 'Constelaciones',
            semanticLabel:
                '${campaign.completedCount} de ${campaign.totalLevels} constelaciones completadas.',
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _StoryStat(
            icon: Icons.lightbulb_rounded,
            iconColor: LumenColors.rose,
            value: '$litBulbs',
            label: 'Faroles',
            semanticLabel: '$litBulbs faroles encendidos.',
          ),
        ),
      ],
    );
  }
}

class _StoryStat extends StatelessWidget {
  const _StoryStat({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
    required this.semanticLabel,
  });

  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      child: ExcludeSemantics(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.045),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(icon, size: 15, color: iconColor),
                    const SizedBox(width: 5),
                    Text(
                      value,
                      style: const TextStyle(
                        fontFamily: 'Outfit',
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        height: 1.1,
                        color: LumenColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 5),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  label,
                  style: AppTypography.bodySmall.copyWith(
                    fontSize: 11,
                    letterSpacing: 0.1,
                    color: LumenColors.textMuted,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ContinueCardLoading extends StatelessWidget {
  const _ContinueCardLoading();

  @override
  Widget build(BuildContext context) {
    return GlassPanel(
      padding: const EdgeInsets.all(24),
      borderRadius: 28,
      child: Row(
        children: <Widget>[
          const SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(
              strokeWidth: 2.2,
              color: LumenColors.aqua,
            ),
          ),
          const SizedBox(width: 14),
          Text(
            'Alineando las estrellas…',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}

class _Reveal extends StatelessWidget {
  const _Reveal({
    required this.animation,
    required this.begin,
    required this.end,
    required this.child,
    required this.offset,
  });

  final Animation<double> animation;
  final double begin;
  final double end;
  final Widget child;
  final Offset offset;

  @override
  Widget build(BuildContext context) {
    final curved = CurvedAnimation(
      parent: animation,
      curve: Interval(begin, end, curve: Curves.easeOutCubic),
    );
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: offset,
          end: Offset.zero,
        ).animate(curved),
        child: child,
      ),
    );
  }
}
