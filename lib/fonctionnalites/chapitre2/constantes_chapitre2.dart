import 'package:flutter/material.dart';

import '../../noyau/theme/couleurs_epoques.dart';

const cyanMachine = Color(0xFF55E7F5);
const orangeMachine = Color(0xFFFFA849);

Widget texteAjuste(
  String texte, {
  required TextStyle style,
  TextAlign textAlign = TextAlign.left,
  Alignment alignment = Alignment.centerLeft,
}) {
  return LayoutBuilder(
    builder: (context, constraints) => FittedBox(
      fit: BoxFit.scaleDown,
      alignment: alignment,
      child: SizedBox(
        width: constraints.maxWidth,
        child: Text(texte, textAlign: textAlign, style: style),
      ),
    ),
  );
}

Widget machineAction({
  required String tooltip,
  required IconData icone,
  required VoidCallback? onPressed,
}) => boutonActionEcran(tooltip: tooltip, icone: icone, onPressed: onPressed);
