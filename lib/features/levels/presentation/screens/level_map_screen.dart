import 'package:flutter/services.dart' show HapticFeedback;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/navigation/lumen_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_panel.dart';
import '../../../../core/widgets/lumen_button.dart';
import '../../../../core/widgets/star_rating_view.dart';
import '../../../game/application/campaign_controller.dart';
import '../../../game/data/level_catalog.dart';
import '../../../game/domain/entities/level.dart';
import '../../../game/presentation/screens/game_screen.dart';
import '../../../home/presentation/widgets/how_to_play_dialog.dart';
import '../../../settings/application/settings_controller.dart';

/// Mapa de la campaña: cuatro capítulos, 24 constelaciones y su progreso.
class LevelMapScreen extends StatelessWidget {
  const LevelMapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final campaign = context.watch<CampaignController>();
    final nextLevel = campaign.nextLevel;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 920),
                  child: _MapHeader(onHelp: () => showHowToPlayDialog(context)),
                ),
              ),
            ),
            Expanded(
              child: campaign.isLoading
                  ? const Center(
                      child: SizedBox(
                        width: 28,
                        height: 28,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.4,
                          color: LumenColors.aqua,
                        ),
                      ),
                    )
                  : Scrollbar(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(20, 10, 20, 38),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 920),
                            child: Column(
                              children: <Widget>[
                                _JourneySummary(campaign: campaign),
                                const SizedBox(height: 16),
                                for (final chapter
                                    in LevelCatalog.chapters) ...<Widget>[
                                  _ChapterSection(
                                    chapter: chapter,
                                    campaign: campaign,
                                    nextLevelId: nextLevel?.id,
                                  ),
                                  if (chapter.index !=
                                      LevelCatalog.chapters.length - 1)
                                    const SizedBox(height: 16),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MapHeader extends StatelessWidget {
  const _MapHeader({required this.onHelp});

  final VoidCallback onHelp;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      children: <Widget>[
        LumenIconButton(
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
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  'Constelaciones',
                  style: textTheme.headlineMedium!.copyWith(fontSize: 26),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Elige un destello y enciende sus faroles.',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodySmall,
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        LumenIconButton(
          icon: Icons.help_outline_rounded,
          tooltip: 'Cómo jugar',
          onPressed: onHelp,
        ),
      ],
    );
  }
}

class _JourneySummary extends StatelessWidget {
  const _JourneySummary({required this.campaign});

  final CampaignController campaign;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return GlassPanel(
      padding: const EdgeInsets.fromLTRB(18, 16, 16, 16),
      borderRadius: 24,
      borderColor: Colors.white.withValues(alpha: 0.1),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  'TU CIELO',
                  style: AppTypography.labelSmall.copyWith(
                    color: LumenColors.aqua,
                    fontSize: 10,
                    letterSpacing: 1.7,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  '${campaign.completedCount} de ${campaign.totalLevels} constelaciones encendidas',
                  style: textTheme.titleLarge!.copyWith(fontSize: 18),
                ),
                const SizedBox(height: 4),
                Text(
                  'Cada estrella cuenta. Ve a tu ritmo.',
                  style: textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
            decoration: BoxDecoration(
              color: LumenColors.gold.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: LumenColors.gold.withValues(alpha: 0.18),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const Icon(
                  Icons.star_rounded,
                  size: 17,
                  color: LumenColors.gold,
                ),
                const SizedBox(width: 5),
                Text(
                  '${campaign.totalStars} / ${campaign.totalPossibleStars}',
                  style: const TextStyle(
                    fontFamily: 'Outfit',
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: LumenColors.textPrimary,
                    height: 1.1,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ChapterSection extends StatelessWidget {
  const _ChapterSection({
    required this.chapter,
    required this.campaign,
    required this.nextLevelId,
  });

  final LevelChapter chapter;
  final CampaignController campaign;
  final int? nextLevelId;

  Color get _accent => LumenAccents.forChapter(chapter.index);

  IconData get _icon => switch (chapter.index % 4) {
    0 => Icons.auto_awesome_rounded,
    1 => Icons.water_rounded,
    2 => Icons.diamond_rounded,
    _ => Icons.favorite_rounded,
  };

  bool get _hasCurrent =>
      chapter.levels.any((level) => level.id == nextLevelId);

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final earnedStars = chapter.levels.fold<int>(
      0,
      (total, level) => total + campaign.starsFor(level.id),
    );
    final possibleStars = chapter.totalStars;
    final accent = _accent;

    return GlassPanel(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      borderRadius: 26,
      borderColor: accent.withValues(alpha: _hasCurrent ? 0.3 : 0.1),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: <Color>[
          Color.lerp(
            const Color(0xFF1B2550),
            accent,
            _hasCurrent ? 0.14 : 0.07,
          )!,
          const Color(0xFF121937).withValues(alpha: 0.94),
          Color.lerp(const Color(0xFF19143E), LumenColors.iris, 0.06)!,
        ],
      ),
      boxShadow: <BoxShadow>[
        BoxShadow(
          color: accent.withValues(alpha: _hasCurrent ? 0.12 : 0.04),
          blurRadius: 44,
          spreadRadius: 1,
        ),
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.25),
          blurRadius: 30,
          offset: const Offset(0, 16),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  color: accent.withValues(alpha: 0.11),
                  border: Border.all(color: accent.withValues(alpha: 0.22)),
                ),
                child: Icon(_icon, size: 20, color: accent),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      chapter.kicker.toUpperCase(),
                      style: AppTypography.labelSmall.copyWith(
                        color: accent.withValues(alpha: 0.92),
                        fontSize: 9.8,
                        letterSpacing: 1.35,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      chapter.title,
                      style: textTheme.headlineMedium!.copyWith(fontSize: 21),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(
                    Icons.star_rounded,
                    size: 15,
                    color: earnedStars > 0
                        ? LumenColors.gold
                        : LumenColors.textMuted.withValues(alpha: 0.6),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '$earnedStars/$possibleStars',
                    style: TextStyle(
                      fontFamily: 'Outfit',
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: earnedStars > 0
                          ? LumenColors.textPrimary
                          : LumenColors.textMuted,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            chapter.description,
            style: textTheme.bodySmall!.copyWith(
              fontSize: 12.8,
              height: 1.45,
              color: LumenColors.textSecondary.withValues(alpha: 0.9),
            ),
          ),
          const SizedBox(height: 15),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 700 ? 6 : 3;
              const spacing = 10.0;
              final cardWidth =
                  (constraints.maxWidth - spacing * (columns - 1)) / columns;
              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: <Widget>[
                  for (final level in chapter.levels)
                    SizedBox(
                      width: cardWidth,
                      child: _LevelCard(
                        level: level,
                        accent: accent,
                        completed: campaign.isCompleted(level.id),
                        unlocked:
                            campaign.isCompleted(level.id) ||
                            campaign.isUnlocked(level.id),
                        current: level.id == nextLevelId,
                        stars: campaign.starsFor(level.id),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _LevelCard extends StatefulWidget {
  const _LevelCard({
    required this.level,
    required this.accent,
    required this.completed,
    required this.unlocked,
    required this.current,
    required this.stars,
  });

  final Level level;
  final Color accent;
  final bool completed;
  final bool unlocked;
  final bool current;
  final int stars;

  @override
  State<_LevelCard> createState() => _LevelCardState();
}

class _LevelCardState extends State<_LevelCard> {
  bool _hovered = false;

  bool get _locked => !widget.unlocked;
  bool get _current => widget.unlocked && widget.current && !widget.completed;

  String get _semanticLabel {
    if (_locked) {
      return 'Nivel ${widget.level.id}, ${widget.level.title}. Bloqueado. Completa la constelación anterior para desbloquearlo.';
    }
    if (widget.completed) {
      return 'Nivel ${widget.level.id}, ${widget.level.title}. Completado con ${widget.stars} de 3 estrellas. Toca para volver a jugar.';
    }
    return 'Nivel ${widget.level.id}, ${widget.level.title}. Siguiente constelación. Toca para jugar.';
  }

  void _handleTap() {
    if (_locked) return;
    if (context.read<SettingsController>().hapticsEnabled) {
      HapticFeedback.selectionClick();
    }
    Navigator.of(
      context,
    ).push(lumenRoute<void>(builder: (_) => GameScreen(level: widget.level)));
  }

  @override
  Widget build(BuildContext context) {
    final accent = widget.accent;

    final Color top;
    final Color bottom;
    final Color border;
    final Color numberColor;
    final Color titleColor;
    final List<BoxShadow> shadows;

    if (_locked) {
      top = const Color(0xFF101632).withValues(alpha: 0.72);
      bottom = const Color(0xFF0D122B).withValues(alpha: 0.72);
      border = Colors.white.withValues(alpha: _hovered ? 0.1 : 0.055);
      numberColor = LumenColors.textMuted.withValues(alpha: 0.55);
      titleColor = LumenColors.textMuted.withValues(alpha: 0.58);
      shadows = const <BoxShadow>[];
    } else if (widget.completed) {
      top = Color.lerp(const Color(0xFF1D2952), accent, 0.16)!;
      bottom = const Color(0xFF111834);
      border = accent.withValues(alpha: _hovered ? 0.55 : 0.28);
      numberColor = accent;
      titleColor = LumenColors.textPrimary;
      shadows = <BoxShadow>[
        BoxShadow(
          color: accent.withValues(alpha: _hovered ? 0.22 : 0.1),
          blurRadius: _hovered ? 28 : 20,
          offset: const Offset(0, 8),
        ),
      ];
    } else {
      top = Color.lerp(const Color(0xFF1C2854), accent, 0.24)!;
      bottom = Color.lerp(const Color(0xFF111834), accent, 0.06)!;
      border = accent.withValues(alpha: _hovered ? 0.8 : 0.55);
      numberColor = accent;
      titleColor = LumenColors.textPrimary;
      shadows = <BoxShadow>[
        BoxShadow(
          color: accent.withValues(
            alpha: _hovered
                ? 0.36
                : _current
                ? 0.26
                : 0.14,
          ),
          blurRadius: _hovered ? 32 : 24,
          offset: const Offset(0, 10),
        ),
      ];
    }

    final radius = BorderRadius.circular(18);

    return Semantics(
      button: !_locked,
      enabled: !_locked,
      label: _semanticLabel,
      onTap: _locked ? null : _handleTap,
      excludeSemantics: true,
      child: MouseRegion(
        cursor: _locked ? SystemMouseCursors.basic : SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: AnimatedScale(
          scale: _hovered && !_locked ? 1.03 : 1,
          duration: const Duration(milliseconds: 140),
          curve: Curves.easeOut,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            height: 112,
            decoration: BoxDecoration(
              borderRadius: radius,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: <Color>[top, bottom],
              ),
              border: Border.all(color: border, width: _current ? 1.3 : 1),
              boxShadow: shadows,
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: _locked ? null : _handleTap,
                borderRadius: radius,
                splashColor: accent.withValues(alpha: 0.14),
                highlightColor: Colors.white.withValues(alpha: 0.035),
                hoverColor: Colors.white.withValues(alpha: 0.035),
                focusColor: Colors.white.withValues(alpha: 0.06),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(11, 11, 11, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Text(
                            widget.level.id.toString().padLeft(2, '0'),
                            style: TextStyle(
                              fontFamily: 'Fraunces',
                              fontSize: 21,
                              fontWeight: FontWeight.w600,
                              height: 1.0,
                              letterSpacing: -0.3,
                              color: numberColor,
                            ),
                          ),
                          const Spacer(),
                          Icon(
                            _locked
                                ? Icons.lock_rounded
                                : widget.completed
                                ? Icons.check_circle_rounded
                                : Icons.play_arrow_rounded,
                            size: 15,
                            color: _locked
                                ? LumenColors.textMuted.withValues(alpha: 0.45)
                                : accent,
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Expanded(
                        child: Align(
                          alignment: Alignment.topLeft,
                          child: Text(
                            widget.level.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: 'Outfit',
                              fontSize: 11.5,
                              fontWeight: FontWeight.w500,
                              height: 1.24,
                              color: titleColor,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      _buildBottom(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottom() {
    if (_locked) {
      return Row(
        children: <Widget>[
          Icon(
            Icons.lock_outline_rounded,
            size: 11,
            color: LumenColors.textMuted.withValues(alpha: 0.5),
          ),
          const SizedBox(width: 3),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                'Bloqueado',
                style: TextStyle(
                  fontFamily: 'Outfit',
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                  color: LumenColors.textMuted.withValues(alpha: 0.55),
                ),
              ),
            ),
          ),
        ],
      );
    }
    if (widget.completed) {
      return FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: StarRatingView(stars: widget.stars, size: 13, gap: 2),
      );
    }
    return Row(
      children: <Widget>[
        Icon(Icons.bolt_rounded, size: 12, color: widget.accent),
        const SizedBox(width: 2),
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              'Siguiente',
              style: TextStyle(
                fontFamily: 'Outfit',
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.1,
                color: LumenAccents.lighten(widget.accent, 0.25),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
