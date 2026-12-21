import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/corazon_button.dart';
import '../../../../core/widgets/corazon_dialog.dart';
import '../../../game/application/campaign_controller.dart';
import '../../../settings/application/settings_controller.dart';

/// Abre los ajustes de experiencia y el reinicio del recorrido.
Future<void> showSettingsDialog(BuildContext context) {
  return showCorazonDialog<void>(context, child: const _SettingsContent());
}

class _SettingsContent extends StatelessWidget {
  const _SettingsContent();

  Future<void> _confirmReset(BuildContext context) async {
    final confirmed = await showCorazonDialog<bool>(
      context,
      child: _ResetConfirmContent(
        onCancel: () => Navigator.of(context).pop(false),
        onConfirm: () => Navigator.of(context).pop(true),
      ),
    );
    if (confirmed != true || !context.mounted) return;

    final campaign = context.read<CampaignController>();
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.maybeOf(context);
    await campaign.resetProgress();
    if (!context.mounted) return;
    navigator.pop();
    messenger?.showSnackBar(
      const SnackBar(
        content: Text(
          'Recorrido reiniciado. El Valle vuelve a estar en calma.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsController>();
    final textTheme = Theme.of(context).textTheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                color: CorazonColors.green.withValues(alpha: 0.1),
                border: Border.all(
                  color: CorazonColors.green.withValues(alpha: 0.24),
                ),
              ),
              child: const Icon(
                Icons.tune_rounded,
                color: CorazonColors.green,
                size: 21,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('Ajustes', style: textTheme.headlineMedium),
                  const SizedBox(height: 2),
                  Text('Un Valle a tu medida.', style: textTheme.bodySmall),
                ],
              ),
            ),
            CorazonIconButton(
              icon: Icons.close_rounded,
              tooltip: 'Cerrar',
              size: 36,
              iconSize: 18,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
        const SizedBox(height: 20),
        _SettingToggle(
          icon: Icons.vibration_rounded,
          title: 'Vibración',
          subtitle: 'Un pulso suave al girar piezas y al completar un rincón.',
          value: settings.hapticsEnabled,
          accent: CorazonColors.green,
          onChanged: (value) => unawaited(
            context.read<SettingsController>().setHapticsEnabled(value),
          ),
        ),
        const SizedBox(height: 10),
        _SettingToggle(
          icon: Icons.landscape_rounded,
          title: 'Movimiento del paisaje',
          subtitle: 'Nubes, río y luciérnagas en movimiento.',
          value: settings.ambientMotion,
          accent: CorazonColors.river,
          onChanged: (value) => unawaited(
            context.read<SettingsController>().setAmbientMotion(value),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'RECORRIDO',
          style: AppTypography.labelSmall.copyWith(
            fontSize: 10,
            color: CorazonColors.inkMuted,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.fromLTRB(14, 13, 14, 14),
          decoration: BoxDecoration(
            color: CorazonColors.red.withValues(alpha: 0.055),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: CorazonColors.red.withValues(alpha: 0.18),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  const Icon(
                    Icons.delete_sweep_rounded,
                    size: 18,
                    color: CorazonColors.red,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Reiniciar recorrido',
                      style: textTheme.titleSmall,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 5),
              Text(
                'Borra estrellas, récords y partidas en curso de este dispositivo.',
                style: textTheme.bodySmall!.copyWith(
                  color: CorazonColors.inkSoft,
                  height: 1.42,
                ),
              ),
              const SizedBox(height: 12),
              CorazonButton(
                label: 'Borrar todo el progreso',
                icon: Icons.restart_alt_rounded,
                variant: CorazonButtonVariant.glass,
                compact: true,
                expand: true,
                onPressed: () => _confirmReset(context),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SettingToggle extends StatelessWidget {
  const _SettingToggle({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.accent,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final Color accent;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 11, 8, 11),
      decoration: BoxDecoration(
        color: CorazonColors.paperLight.withValues(alpha: 0.66),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: CorazonColors.ink.withValues(alpha: 0.1)),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(13),
              color: accent.withValues(alpha: 0.1),
              border: Border.all(color: accent.withValues(alpha: 0.2)),
            ),
            child: Icon(icon, size: 19, color: accent),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(title, style: textTheme.titleSmall),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: textTheme.bodySmall!.copyWith(
                    fontSize: 11.5,
                    height: 1.38,
                    color: CorazonColors.inkSoft.withValues(alpha: 0.9),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Switch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}

class _ResetConfirmContent extends StatelessWidget {
  const _ResetConfirmContent({required this.onCancel, required this.onConfirm});

  final VoidCallback onCancel;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 54,
          height: 54,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: CorazonColors.red.withValues(alpha: 0.1),
            border: Border.all(color: CorazonColors.red.withValues(alpha: 0.3)),
          ),
          child: const Icon(
            Icons.delete_sweep_rounded,
            color: CorazonColors.red,
            size: 26,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          '¿Reiniciar todo el recorrido?',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 8),
        Text(
          'Se borrarán todas tus estrellas, tus récords y las partidas en curso. Los 24 rincones de Tuluá volverán a estar en silencio. Esta acción no se puede deshacer.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium!
              .copyWith(color: CorazonColors.inkSoft),
        ),
        const SizedBox(height: 22),
        CorazonButton(
          label: 'Borrar todo',
          icon: Icons.delete_outline_rounded,
          variant: CorazonButtonVariant.danger,
          expand: true,
          onPressed: onConfirm,
        ),
        const SizedBox(height: 10),
        CorazonButton(
          label: 'Cancelar',
          variant: CorazonButtonVariant.glass,
          compact: true,
          expand: true,
          onPressed: onCancel,
        ),
      ],
    );
  }
}
