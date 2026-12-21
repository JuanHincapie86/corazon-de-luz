import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/widgets/valle_background.dart';
import '../features/settings/application/settings_controller.dart';

/// Fondo del valle al atardecer, compartido por todas las rutas para dar
/// continuidad a la experiencia y evitar parpadeos en las transiciones.
class ValleBackdrop extends StatelessWidget {
  const ValleBackdrop({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ambientMotion = context.select<SettingsController, bool>(
      (settings) => settings.ambientMotion,
    );
    final reduceMotion = MediaQuery.of(context).disableAnimations;

    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        ValleBackground(motionEnabled: ambientMotion && !reduceMotion),
        child,
      ],
    );
  }
}
