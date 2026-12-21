import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/lumen_button.dart';
import '../../../../core/widgets/lumen_dialog.dart';
import '../../../game/application/campaign_controller.dart';
import '../../../settings/application/settings_controller.dart';

/// Abre los ajustes de experiencia y el reinicio de la campaña.
Future<void> showSettingsDialog(BuildContext context) {
  return showLumenDialog<void>(context, child: const _SettingsContent());
}

class _SettingsContent extends StatelessWidget {
  const _SettingsContent();

  Future<void> _confirmReset(BuildContext context) async {
    final confirmed = await showLumenDialog<bool>(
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
        content: Text('Viaje reiniciado. El cielo vuelve a estar en calma.'),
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
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                color: LumenColors.aqua.withValues(alpha: 0.1),
                border: Border.all(
                  color: LumenColors.aqua.withValues(alpha: 0.22),
                ),
              ),
              child: const Icon(
                Icons.tune_rounded,
                color: LumenColors.aqua,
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
                  Text('Un cielo a tu medida.', style: textTheme.bodySmall),
                ],
              ),
            ),
            LumenIconButton(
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
          subtitle: 'Un pulso suave al girar piezas y al completar un nivel.',
          value: settings.hapticsEnabled,
          accent: LumenColors.aqua,
          onChanged: (value) => unawaited(
            context.read<SettingsController>().setHapticsEnabled(value),
          ),
        ),
        const SizedBox(height: 10),
        _SettingToggle(
          icon: Icons.auto_awesome_rounded,
          title: 'Movimiento ambiental',
          subtitle: 'Estrellas, luciérnagas y luz viajando por los circuitos.',
          value: settings.ambientMotion,
          accent: LumenColors.iris,
          onChanged: (value) => unawaited(
            context.read<SettingsController>().setAmbientMotion(value),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'PROGRESO',
          style: AppTypography.labelSmall.copyWith(fontSize: 10),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.fromLTRB(14, 13, 14, 14),
          decoration: BoxDecoration(
            color: LumenColors.coral.withValues(alpha: 0.055),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: LumenColors.coral.withValues(alpha: 0.16),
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
                    color: LumenColors.coral,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text('Reiniciar viaje', style: textTheme.titleSmall),
                  ),
                ],
              ),
              const SizedBox(height: 5),
              Text(
                'Borra estrellas, récords y partidas en curso de este dispositivo.',
                style: textTheme.bodySmall!.copyWith(
                  color: LumenColors.textSecondary,
                  height: 1.42,
                ),
              ),
              const SizedBox(height: 12),
              LumenButton(
                label: 'Borrar todo el progreso',
                icon: Icons.restart_alt_rounded,
                variant: LumenButtonVariant.glass,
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
        color: Colors.white.withValues(alpha: 0.045),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(13),
              color: accent.withValues(alpha: 0.1),
              border: Border.all(color: accent.withValues(alpha: 0.18)),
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
                    color: LumenColors.textSecondary.withValues(alpha: 0.85),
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
            color: LumenColors.coral.withValues(alpha: 0.1),
            border: Border.all(
              color: LumenColors.coral.withValues(alpha: 0.28),
            ),
          ),
          child: const Icon(
            Icons.delete_sweep_rounded,
            color: LumenColors.coral,
            size: 26,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          '¿Reiniciar todo el viaje?',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 8),
        Text(
          'Se borrarán todas tus estrellas, tus récords y las partidas en curso. Las 24 constelaciones volverán a estar en silencio. Esta acción no se puede deshacer.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 22),
        LumenButton(
          label: 'Borrar todo',
          icon: Icons.delete_outline_rounded,
          variant: LumenButtonVariant.danger,
          expand: true,
          onPressed: onConfirm,
        ),
        const SizedBox(height: 10),
        LumenButton(
          label: 'Cancelar',
          variant: LumenButtonVariant.glass,
          compact: true,
          expand: true,
          onPressed: onCancel,
        ),
      ],
    );
  }
}
