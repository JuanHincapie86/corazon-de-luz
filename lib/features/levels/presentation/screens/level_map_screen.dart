import 'package:flutter/services.dart' show HapticFeedback;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/navigation/corazon_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/corazon_button.dart';
import '../../../../core/widgets/paper_panel.dart';
import '../../../../core/widgets/star_rating_view.dart';
import '../../../game/application/campaign_controller.dart';
import '../../../game/data/level_catalog.dart';
import '../../../game/domain/entities/level.dart';
import '../../../game/presentation/screens/game_screen.dart';
import '../../../home/presentation/widgets/how_to_play_dialog.dart';
import '../../../settings/application/settings_controller.dart';

/// Mapa del recorrido: cuatro capítulos, 24 rincones de Tuluá y su progreso.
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
                          color: CorazonColors.green,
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
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  'Rincones de Tuluá',
                  style: textTheme.headlineMedium!.copyWith(fontSize: 27),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Elige un rincón y enciende sus faroles.',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodySmall,
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        CorazonIconButton(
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
    return PaperPanel(
      padding: const EdgeInsets.fromLTRB(18, 16, 16, 16),
      borderRadius: 24,
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  'TU RECORRIDO',
                  style: AppTypography.labelSmall.copyWith(
                    color: CorazonColors.green,
                    fontSize: 10,
                    letterSpacing: 1.7,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${campaign.completedCount} de ${campaign.totalLevels} rincones encendidos',
                  style: textTheme.titleLarge!.copyWith(fontSize: 18),
                ),
                const SizedBox(height: 4),
                Text(
                  'Cada farol cuenta. Ve a tu ritmo.',
                  style: textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
            decoration: BoxDecoration(
              color: CorazonColors.gold.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: CorazonColors.gold.withValues(alpha: 0.36),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const Icon(
                  Icons.star_rounded,
                  size: 17,
                  color: CorazonColors.goldDeep,
                ),
                const SizedBox(width: 5),
                Text(
                  '${campaign.totalStars} / ${campaign.totalPossibleStars}',
                  style: const TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: CorazonColors.ink,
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

  Color get _accent => ValleAccents.forChapter(chapter.index);

  IconData get _icon => switch (chapter.index % 4) {
    0 => Icons.wb_sunny_rounded,
    1 => Icons.water_rounded,
    2 => Icons.celebration_rounded,
    _ => Icons.favorite_rounded,
  };

  bool get _hasCurrent =>
      chapter.levels.any((level) => level.id == nextLevelId);

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final accent = _accent;
    final accentInk = ValleAccents.inkFor(accent);
    final earnedStars = chapter.levels.fold<int>(
      0,
      (total, level) => total + campaign.starsFor(level.id),
    );

    return PaperPanel(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      borderRadius: 26,
      borderColor: _hasCurrent
          ? accent.withValues(alpha: 0.6)
          : const Color(0xFFD8B88A),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: <Color>[
          Color.lerp(
            CorazonColors.paperLight,
            accent,
            _hasCurrent ? 0.12 : 0.06,
          )!,
          CorazonColors.paperLight,
          Color.lerp(CorazonColors.paperDeep, accent, 0.08)!,
        ],
      ),
      boxShadow: <BoxShadow>[
        BoxShadow(
          color: accent.withValues(alpha: _hasCurrent ? 0.2 : 0.08),
          blurRadius: 40,
          spreadRadius: 1,
        ),
        BoxShadow(
          color: CorazonColors.cocoa.withValues(alpha: 0.16),
          blurRadius: 28,
          offset: const Offset(0, 14),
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
                  color: accent.withValues(alpha: 0.14),
                  border: Border.all(color: accent.withValues(alpha: 0.34)),
                ),
                child: Icon(_icon, size: 20, color: accentInk),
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
                        color: accentInk,
                        fontSize: 9.8,
                        letterSpacing: 1.3,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      chapter.title,
                      style: textTheme.headlineMedium!.copyWith(fontSize: 22),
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
                    size: 16,
                    color: earnedStars > 0
                        ? CorazonColors.goldDeep
                        : CorazonColors.inkMuted.withValues(alpha: 0.5),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '$earnedStars/${chapter.totalStars}',
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: earnedStars > 0
                          ? CorazonColors.ink
                          : CorazonColors.inkMuted,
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
              color: CorazonColors.inkSoft.withValues(alpha: 0.92),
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
      return 'Rincón ${widget.level.id}, ${widget.level.title}. Bloqueado. Enciende el rincón anterior para desbloquearlo.';
    }
    if (widget.completed) {
      return 'Rincón ${widget.level.id}, ${widget.level.title}. Completado con ${widget.stars} de 3 estrellas. Toca para volver a jugar.';
    }
    return 'Rincón ${widget.level.id}, ${widget.level.title}. Siguiente rincón. Toca para jugar.';
  }

  void _handleTap() {
    if (_locked) return;
    if (context.read<SettingsController>().hapticsEnabled) {
      HapticFeedback.selectionClick();
    }
    Navigator.of(
      context,
    ).push(corazonRoute<void>(builder: (_) => GameScreen(level: widget.level)));
  }

  @override
  Widget build(BuildContext context) {
    final accent = widget.accent;
    final accentInk = ValleAccents.inkFor(accent);

    final Color top;
    final Color bottom;
    final Color border;
    final Color numberColor;
    final Color titleColor;
    final List<BoxShadow> shadows;

    if (_locked) {
      top = const Color(0xFFF1E2C7);
      bottom = const Color(0xFFE8D5B3);
      border = CorazonColors.ink.withValues(alpha: _hovered ? 0.15 : 0.08);
      numberColor = CorazonColors.inkMuted.withValues(alpha: 0.62);
      titleColor = CorazonColors.inkMuted.withValues(alpha: 0.78);
      shadows = const <BoxShadow>[];
    } else if (widget.completed) {
      top = const Color(0xFFFFFCF5);
      bottom = Color.lerp(CorazonColors.paperDeep, accent, 0.14)!;
      border = accent.withValues(alpha: _hovered ? 0.8 : 0.55);
      numberColor = accentInk;
      titleColor = CorazonColors.ink;
      shadows = <BoxShadow>[
        BoxShadow(
          color: accent.withValues(alpha: _hovered ? 0.28 : 0.16),
          blurRadius: _hovered ? 28 : 20,
          offset: const Offset(0, 8),
        ),
      ];
    } else {
      top = Color.lerp(CorazonColors.paperLight, accent, 0.24)!;
      bottom = Color.lerp(CorazonColors.paperLight, accent, 0.08)!;
      border = accent.withValues(alpha: _hovered ? 0.95 : 0.75);
      numberColor = accentInk;
      titleColor = CorazonColors.ink;
      shadows = <BoxShadow>[
        BoxShadow(
          color: accent.withValues(
            alpha: _hovered ? 0.38 : (_current ? 0.28 : 0.14),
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
            height: 113,
            decoration: BoxDecoration(
              borderRadius: radius,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: <Color>[top, bottom],
              ),
              border: Border.all(color: border, width: _current ? 1.5 : 1.1),
              boxShadow: shadows,
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: _locked ? null : _handleTap,
                borderRadius: radius,
                splashColor: accent.withValues(alpha: 0.14),
                highlightColor: CorazonColors.ink.withValues(alpha: 0.035),
                hoverColor: CorazonColors.ink.withValues(alpha: 0.035),
                focusColor: CorazonColors.ink.withValues(alpha: 0.05),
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
                              fontFamily: 'Caprasimo',
                              fontSize: 22,
                              fontWeight: FontWeight.w400,
                              height: 1.0,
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
                            size: 16,
                            color: _locked
                                ? CorazonColors.inkMuted.withValues(alpha: 0.5)
                                : widget.completed
                                ? CorazonColors.green
                                : accentInk,
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Expanded(
                        child: Align(
                          alignment: Alignment.topLeft,
                          child: Text(
                            widget.level.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: 'Manrope',
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              height: 1.24,
                              color: titleColor,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      _buildBottom(accentInk),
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

  Widget _buildBottom(Color accentInk) {
    if (_locked) {
      return Row(
        children: <Widget>[
          Icon(
            Icons.lock_outline_rounded,
            size: 11,
            color: CorazonColors.inkMuted.withValues(alpha: 0.6),
          ),
          const SizedBox(width: 3),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                'Bloqueado',
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: CorazonColors.inkMuted.withValues(alpha: 0.75),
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
        child: StarRatingView(stars: widget.stars, size: 14, gap: 2),
      );
    }
    return Row(
      children: <Widget>[
        Icon(Icons.bolt_rounded, size: 12, color: accentInk),
        const SizedBox(width: 2),
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              'Siguiente',
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 10.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.1,
                color: accentInk,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
