import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/brand_mark.dart';
import '../../../../core/widgets/corazon_button.dart';
import '../../../../core/widgets/corazon_dialog.dart';

/// Abre la guía rápida de reglas y estrellas.
Future<void> showHowToPlayDialog(BuildContext context) {
  return showCorazonDialog<void>(context, child: const _HowToPlayContent());
}

class _HowToPlayContent extends StatelessWidget {
  const _HowToPlayContent();

  static const List<({String title, String body, Color start, Color end})>
  _steps = <({String title, String body, Color start, Color end})>[
    (
      title: 'Gira las piezas',
      body: 'Toca un conducto para girarlo en sentido horario. El sol dorado y los faroles están anclados: ellos marcan el rumbo.',
      start: Color(0xFF2E7D5B),
      end: Color(0xFF58A27B),
    ),
    (
      title: 'Lleva la luz a cada farol',
      body: 'La energía viaja entre puertas que se miran de frente. Cuando todos los faroles brillen, el rincón despertará.',
      start: Color(0xFFC8403A),
      end: Color(0xFFE06A55),
    ),
    (
      title: 'Pule tu recorrido',
      body: 'Gana tres estrellas si resuelves sin pistas y a lo sumo un giro por encima del par. Tienes tres pistas por intento.',
      start: Color(0xFFE2A23A),
      end: Color(0xFFF2C36D),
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
            const CorazonMark(size: 44),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('Cómo jugar', style: textTheme.headlineMedium),
                  const SizedBox(height: 2),
                  Text(
                    'Tres pasos para encender el Valle.',
                    style: textTheme.bodySmall,
                  ),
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
        for (var index = 0; index < _steps.length; index++) ...<Widget>[
          _StepRow(number: index + 1, step: _steps[index]),
          if (index != _steps.length - 1) const SizedBox(height: 14),
        ],
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: CorazonColors.green.withValues(alpha: 0.07),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: CorazonColors.green.withValues(alpha: 0.18),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Padding(
                padding: EdgeInsets.only(top: 1),
                child: Icon(
                  Icons.keyboard_rounded,
                  size: 17,
                  color: CorazonColors.green,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'En teclado puedes usar Tab para recorrer las piezas y Espacio o Intro para girarlas. Deshacer está a un toque.',
                  style: textTheme.bodySmall!.copyWith(
                    color: CorazonColors.inkSoft,
                    height: 1.45,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        CorazonButton(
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
  final ({String title, String body, Color start, Color end}) step;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final numberColor = number == 3 ? CorazonColors.ink : CorazonColors.cream;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          width: 32,
          height: 32,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: <Color>[step.start, step.end],
            ),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: step.start.withValues(alpha: 0.25),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Text(
            '$number',
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: numberColor,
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
                  color: CorazonColors.inkSoft,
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
