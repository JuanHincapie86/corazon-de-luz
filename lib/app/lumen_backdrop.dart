import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/widgets/aurora_background.dart';
import '../features/settings/application/settings_controller.dart';

/// Fondo persistente detrás de todas las rutas. Mantenerlo en el constructor
/// de [MaterialApp] evita parpadeos durante las transiciones.
class LumenBackdrop extends StatelessWidget {
  const LumenBackdrop({super.key, required this.child});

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
        AuroraBackground(motionEnabled: ambientMotion && !reduceMotion),
        child,
      ],
    );
  }
}
