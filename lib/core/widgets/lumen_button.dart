import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

enum LumenButtonVariant { primary, glass, gold, danger }

/// Botón principal de la interfaz, con brillo, escala al pulsar y foco visible.
class LumenButton extends StatefulWidget {
  const LumenButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.trailingIcon,
    this.variant = LumenButtonVariant.primary,
    this.expand = false,
    this.compact = false,
    this.semanticLabel,
  }) : assert(label != '' || semanticLabel != null);

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final IconData? trailingIcon;
  final LumenButtonVariant variant;
  final bool expand;
  final bool compact;
  final String? semanticLabel;

  @override
  State<LumenButton> createState() => _LumenButtonState();
}

class _LumenButtonState extends State<LumenButton> {
  bool _hovered = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    final palette = _paletteFor(widget.variant, enabled);
    final radius = BorderRadius.circular(widget.compact ? 16 : 20);

    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.semanticLabel ?? widget.label,
      onTap: widget.onPressed,
      excludeSemantics: true,
      child: MouseRegion(
        cursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
        onEnter: (_) => enabled ? setState(() => _hovered = true) : null,
        onExit: (_) => enabled ? setState(() => _hovered = false) : null,
        child: AnimatedScale(
          scale: !enabled
              ? 1
              : _pressed
              ? 0.97
              : _hovered
              ? 1.018
              : 1,
          duration: const Duration(milliseconds: 130),
          curve: Curves.easeOut,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
            decoration: BoxDecoration(
              borderRadius: radius,
              gradient: palette.gradient,
              color: palette.color,
              border: palette.border,
              boxShadow: !enabled
                  ? const <BoxShadow>[]
                  : _hovered
                  ? palette.hoverShadow
                  : palette.shadow,
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: widget.onPressed,
                onHighlightChanged: (value) {
                  if (enabled && mounted) setState(() => _pressed = value);
                },
                borderRadius: radius,
                splashColor: palette.splash,
                highlightColor: Colors.transparent,
                hoverColor: Colors.transparent,
                focusColor: Colors.white.withValues(alpha: 0.06),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: widget.compact ? 18 : 26,
                    vertical: widget.compact ? 12 : 16,
                  ),
                  child: Row(
                    mainAxisSize: widget.expand
                        ? MainAxisSize.max
                        : MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      if (widget.icon != null) ...<Widget>[
                        Icon(
                          widget.icon,
                          size: widget.compact ? 18 : 20,
                          color: palette.foreground,
                        ),
                        if (widget.label.isNotEmpty)
                          SizedBox(width: widget.compact ? 8 : 10),
                      ],
                      if (widget.label.isNotEmpty)
                        Flexible(
                          child: Text(
                            widget.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: 'Outfit',
                              fontSize: widget.compact ? 14 : 15.5,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.1,
                              color: palette.foreground,
                            ),
                          ),
                        ),
                      if (widget.trailingIcon != null) ...<Widget>[
                        if (widget.label.isNotEmpty)
                          SizedBox(width: widget.compact ? 8 : 10),
                        Icon(
                          widget.trailingIcon,
                          size: widget.compact ? 18 : 20,
                          color: palette.foreground,
                        ),
                      ],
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

  _ButtonPalette _paletteFor(LumenButtonVariant variant, bool enabled) {
    switch (variant) {
      case LumenButtonVariant.primary:
        return _ButtonPalette(
          gradient: enabled
              ? const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: <Color>[Color(0xFF7DEAF6), Color(0xFFB8B3FF)],
                )
              : LinearGradient(
                  colors: <Color>[
                    Colors.white.withValues(alpha: 0.14),
                    Colors.white.withValues(alpha: 0.08),
                  ],
                ),
          foreground: enabled ? LumenColors.ink : LumenColors.textMuted,
          splash: LumenColors.ink.withValues(alpha: 0.12),
          shadow: <BoxShadow>[
            BoxShadow(
              color: LumenColors.aqua.withValues(alpha: enabled ? 0.28 : 0),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ],
          hoverShadow: <BoxShadow>[
            BoxShadow(
              color: LumenColors.aqua.withValues(alpha: enabled ? 0.42 : 0),
              blurRadius: 34,
              spreadRadius: 1,
              offset: const Offset(0, 12),
            ),
            BoxShadow(
              color: LumenColors.iris.withValues(alpha: enabled ? 0.2 : 0),
              blurRadius: 44,
              offset: const Offset(0, 18),
            ),
          ],
        );
      case LumenButtonVariant.gold:
        return _ButtonPalette(
          gradient: enabled
              ? const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: <Color>[Color(0xFFFFD994), Color(0xFFFFB879)],
                )
              : LinearGradient(
                  colors: <Color>[
                    Colors.white.withValues(alpha: 0.14),
                    Colors.white.withValues(alpha: 0.08),
                  ],
                ),
          foreground: enabled ? LumenColors.ink : LumenColors.textMuted,
          splash: LumenColors.ink.withValues(alpha: 0.12),
          shadow: <BoxShadow>[
            BoxShadow(
              color: LumenColors.gold.withValues(alpha: enabled ? 0.25 : 0),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ],
          hoverShadow: <BoxShadow>[
            BoxShadow(
              color: LumenColors.gold.withValues(alpha: enabled ? 0.4 : 0),
              blurRadius: 34,
              spreadRadius: 1,
              offset: const Offset(0, 12),
            ),
          ],
        );
      case LumenButtonVariant.glass:
        return _ButtonPalette(
          color: Colors.white.withValues(alpha: enabled ? 0.055 : 0.03),
          border: Border.all(
            color: Colors.white.withValues(alpha: enabled ? 0.16 : 0.07),
          ),
          foreground: enabled ? LumenColors.textPrimary : LumenColors.textMuted,
          splash: Colors.white.withValues(alpha: 0.1),
          shadow: const <BoxShadow>[],
          hoverShadow: <BoxShadow>[
            BoxShadow(
              color: LumenColors.aqua.withValues(alpha: enabled ? 0.14 : 0),
              blurRadius: 26,
              offset: const Offset(0, 8),
            ),
          ],
        );
      case LumenButtonVariant.danger:
        return _ButtonPalette(
          gradient: enabled
              ? const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: <Color>[Color(0xFFFFA6A6), Color(0xFFFF7F93)],
                )
              : LinearGradient(
                  colors: <Color>[
                    Colors.white.withValues(alpha: 0.14),
                    Colors.white.withValues(alpha: 0.08),
                  ],
                ),
          foreground: enabled ? LumenColors.ink : LumenColors.textMuted,
          splash: LumenColors.ink.withValues(alpha: 0.12),
          shadow: <BoxShadow>[
            BoxShadow(
              color: LumenColors.coral.withValues(alpha: enabled ? 0.24 : 0),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ],
          hoverShadow: <BoxShadow>[
            BoxShadow(
              color: LumenColors.coral.withValues(alpha: enabled ? 0.38 : 0),
              blurRadius: 34,
              spreadRadius: 1,
              offset: const Offset(0, 12),
            ),
          ],
        );
    }
  }
}

class _ButtonPalette {
  const _ButtonPalette({
    this.gradient,
    this.color,
    this.border,
    required this.foreground,
    required this.splash,
    required this.shadow,
    required this.hoverShadow,
  });

  final Gradient? gradient;
  final Color? color;
  final Border? border;
  final Color foreground;
  final Color splash;
  final List<BoxShadow> shadow;
  final List<BoxShadow> hoverShadow;
}

/// Botón de icono redondeado con fondo de vidrio y tooltip accesible.
class LumenIconButton extends StatelessWidget {
  const LumenIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    required this.tooltip,
    this.size = 44,
    this.iconSize = 21,
    this.foregroundColor,
    this.backgroundColor,
    this.backgroundAlpha = 0.06,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String tooltip;
  final double size;
  final double iconSize;
  final Color? foregroundColor;
  final Color? backgroundColor;
  final double backgroundAlpha;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return Tooltip(
      message: tooltip,
      child: IconButton(
        onPressed: onPressed,
        icon: Icon(icon, size: iconSize),
        style: IconButton.styleFrom(
          fixedSize: Size.square(size),
          minimumSize: Size.square(size),
          maximumSize: Size.square(size),
          padding: EdgeInsets.zero,
          backgroundColor:
              backgroundColor ??
              Colors.white.withValues(alpha: backgroundAlpha),
          foregroundColor: foregroundColor ?? LumenColors.textPrimary,
          disabledForegroundColor: LumenColors.textMuted.withValues(
            alpha: 0.35,
          ),
          disabledBackgroundColor: Colors.white.withValues(alpha: 0.025),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(size * 0.34),
            side: BorderSide(
              color: enabled
                  ? Colors.white.withValues(alpha: 0.13)
                  : Colors.white.withValues(alpha: 0.05),
            ),
          ),
        ),
      ),
    );
  }
}
