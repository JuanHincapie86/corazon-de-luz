import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/brand_mark.dart';
import '../../../../core/widgets/lumen_button.dart';
import '../../../../core/widgets/lumen_dialog.dart';

/// Abre la guía rápida de reglas y estrellas.
Future<void> showHowToPlayDialog(BuildContext context) {
  return showLumenDialog<void>(context, child: const _HowToPlayContent());
}

class _HowToPlayContent extends StatelessWidget {
  const _HowToPlayContent();

  static const List<({String title, String body})> _steps =
      <({String title, String body})>[
        (
          title: 'Gira los conductos',
          body: 'Toca una pieza para girarla en sentido horario. La fuente dorada y los faroles están anclados: ellos marcan el rumbo.',
        ),
        (
          title: 'Lleva la luz a cada farol',
          body: 'La energía viaja entre puertos que se miran frente a frente. Cuando todos los faroles brillen, la constelación despertará.',
        ),
        (
          title: 'Pule tu constelación',
          body: 'Gana tres estrellas si resuelves sin pistas y a lo sumo un giro por encima del par. Tienes tres pistas por intento.',
        ),
      ];

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            const BrandMark(size: 42),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('Cómo jugar', style: textTheme.headlineMedium),
                  const SizedBox(height: 2),
                  Text(
                    'Un ritual de luz en tres pasos.',
                    style: textTheme.bodySmall,
                  ),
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
        for (var index = 0; index < _steps.length; index++) ...<Widget>[
          _StepRow(number: index + 1, step: _steps[index]),
          if (index != _steps.length - 1) const SizedBox(height: 14),
        ],
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: LumenColors.aqua.withValues(alpha: 0.07),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: LumenColors.aqua.withValues(alpha: 0.16)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Padding(
                padding: EdgeInsets.only(top: 1),
                child: Icon(
                  Icons.keyboard_rounded,
                  size: 17,
                  color: LumenColors.aqua,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'En teclado puedes usar Tab para recorrer las piezas y Espacio o Intro para girarlas. Deshacer está a un toque.',
                  style: textTheme.bodySmall!.copyWith(
                    color: LumenColors.textSecondary,
                    height: 1.45,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        LumenButton(
          label: 'Entendido',
          icon: Icons.auto_awesome_rounded,
          expand: true,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({required this.number, required this.step});

  final int number;
  final ({String title, String body}) step;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          width: 32,
          height: 32,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: <Color>[LumenColors.aqua, Color(0xFFB8B3FF)],
            ),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: LumenColors.aqua.withValues(alpha: 0.25),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Text(
            '$number',
            style: const TextStyle(
              fontFamily: 'Outfit',
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: LumenColors.ink,
              height: 1,
            ),
          ),
        ),
        const SizedBox(width: 13),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(step.title, style: textTheme.titleMedium),
              const SizedBox(height: 3),
              Text(
                step.body,
                style: textTheme.bodySmall!.copyWith(
                  color: LumenColors.textSecondary,
                  fontSize: 13,
                  height: 1.48,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
