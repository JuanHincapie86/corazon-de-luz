import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

enum CorazonButtonVariant { primary, glass, gold, danger }

/// Botón principal de «Corazón de Luz», con relieve, escala al pulsar y foco
/// visible. El verde de la bandera tulueña conduce las acciones principales; el
/// oro y el rojo quedan para celebraciones y avisos.
class CorazonButton extends StatefulWidget {
  const CorazonButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.trailingIcon,
    this.variant = CorazonButtonVariant.primary,
    this.expand = false,
    this.compact = false,
    this.semanticLabel,
  }) : assert(label != '' || semanticLabel != null);

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final IconData? trailingIcon;
  final CorazonButtonVariant variant;
  final bool expand;
  final bool compact;
  final String? semanticLabel;

  @override
  State<CorazonButton> createState() => _CorazonButtonState();
}

class _CorazonButtonState extends State<CorazonButton> {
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
                focusColor: CorazonColors.ink.withValues(alpha: 0.06),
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
                              fontFamily: 'Manrope',
                              fontSize: widget.compact ? 14 : 15.5,
                              fontWeight: FontWeight.w800,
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

  _ButtonPalette _paletteFor(CorazonButtonVariant variant, bool enabled) {
    switch (variant) {
      case CorazonButtonVariant.primary:
        return _ButtonPalette(
          gradient: enabled
              ? const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: <Color>[Color(0xFF247154), Color(0xFF35936C)],
                )
              : const LinearGradient(
                  colors: <Color>[Color(0xFFE7D6B9), Color(0xFFDCC7A6)],
                ),
          foreground: enabled ? CorazonColors.cream : CorazonColors.inkMuted,
          splash: CorazonColors.cream.withValues(alpha: 0.16),
          border: Border.all(
            color: enabled
                ? CorazonColors.greenDeep.withValues(alpha: 0.35)
                : CorazonColors.ink.withValues(alpha: 0.08),
          ),
          shadow: <BoxShadow>[
            BoxShadow(
              color: CorazonColors.greenDeep.withValues(
                alpha: enabled ? 0.3 : 0,
              ),
              blurRadius: 22,
              offset: const Offset(0, 10),
            ),
          ],
          hoverShadow: <BoxShadow>[
            BoxShadow(
              color: CorazonColors.greenDeep.withValues(
                alpha: enabled ? 0.42 : 0,
              ),
              blurRadius: 32,
              spreadRadius: 1,
              offset: const Offset(0, 12),
            ),
            BoxShadow(
              color: CorazonColors.gold.withValues(alpha: enabled ? 0.2 : 0),
              blurRadius: 36,
              offset: const Offset(0, 14),
            ),
          ],
        );
      case CorazonButtonVariant.gold:
        return _ButtonPalette(
          gradient: enabled
              ? const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: <Color>[Color(0xFFF3C972), Color(0xFFDE9F39)],
                )
              : const LinearGradient(
                  colors: <Color>[Color(0xFFE7D6B9), Color(0xFFDCC7A6)],
                ),
          foreground: enabled ? CorazonColors.ink : CorazonColors.inkMuted,
          splash: CorazonColors.ink.withValues(alpha: 0.1),
          border: Border.all(
            color: enabled
                ? CorazonColors.goldDeep.withValues(alpha: 0.4)
                : CorazonColors.ink.withValues(alpha: 0.08),
          ),
          shadow: <BoxShadow>[
            BoxShadow(
              color: CorazonColors.goldDeep.withValues(
                alpha: enabled ? 0.28 : 0,
              ),
              blurRadius: 22,
              offset: const Offset(0, 10),
            ),
          ],
          hoverShadow: <BoxShadow>[
            BoxShadow(
              color: CorazonColors.goldDeep.withValues(
                alpha: enabled ? 0.4 : 0,
              ),
              blurRadius: 32,
              spreadRadius: 1,
              offset: const Offset(0, 12),
            ),
          ],
        );
      case CorazonButtonVariant.glass:
        return _ButtonPalette(
          color: enabled
              ? CorazonColors.paperLight.withValues(alpha: 0.82)
              : CorazonColors.paperDeep.withValues(alpha: 0.6),
          border: Border.all(
            color: CorazonColors.ink.withValues(alpha: enabled ? 0.18 : 0.08),
          ),
          foreground: enabled ? CorazonColors.ink : CorazonColors.inkMuted,
          splash: CorazonColors.green.withValues(alpha: 0.12),
          shadow: <BoxShadow>[
            BoxShadow(
              color: CorazonColors.cocoa.withValues(alpha: enabled ? 0.1 : 0),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
          hoverShadow: <BoxShadow>[
            BoxShadow(
              color: CorazonColors.greenDeep.withValues(
                alpha: enabled ? 0.2 : 0,
              ),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        );
      case CorazonButtonVariant.danger:
        return _ButtonPalette(
          gradient: enabled
              ? const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: <Color>[Color(0xFFD9544A), Color(0xFFB93733)],
                )
              : const LinearGradient(
                  colors: <Color>[Color(0xFFE7D6B9), Color(0xFFDCC7A6)],
                ),
          foreground: enabled ? CorazonColors.cream : CorazonColors.inkMuted,
          splash: CorazonColors.cream.withValues(alpha: 0.16),
          border: Border.all(
            color: enabled
                ? CorazonColors.redDeep.withValues(alpha: 0.35)
                : CorazonColors.ink.withValues(alpha: 0.08),
          ),
          shadow: <BoxShadow>[
            BoxShadow(
              color: CorazonColors.redDeep.withValues(
                alpha: enabled ? 0.26 : 0,
              ),
              blurRadius: 22,
              offset: const Offset(0, 10),
            ),
          ],
          hoverShadow: <BoxShadow>[
            BoxShadow(
              color: CorazonColors.redDeep.withValues(alpha: enabled ? 0.4 : 0),
              blurRadius: 32,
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

/// Botón de icono redondeado con fondo de papel, borde cálido y tooltip.
class CorazonIconButton extends StatelessWidget {
  const CorazonIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    required this.tooltip,
    this.size = 44,
    this.iconSize = 21,
    this.foregroundColor,
    this.backgroundColor,
    this.backgroundAlpha = 0.82,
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
              CorazonColors.paperLight.withValues(alpha: backgroundAlpha),
          foregroundColor: foregroundColor ?? CorazonColors.ink,
          disabledForegroundColor: CorazonColors.inkMuted.withValues(
            alpha: 0.4,
          ),
          disabledBackgroundColor: CorazonColors.paperDeep.withValues(
            alpha: 0.55,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(size * 0.34),
            side: BorderSide(
              color: enabled
                  ? CorazonColors.ink.withValues(alpha: 0.16)
                  : CorazonColors.ink.withValues(alpha: 0.06),
            ),
          ),
        ),
      ),
    );
  }
}
