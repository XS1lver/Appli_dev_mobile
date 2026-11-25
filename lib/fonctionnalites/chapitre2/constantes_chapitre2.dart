import 'package:flutter/material.dart';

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
}) {
  return Padding(
    padding: const EdgeInsets.all(8),
    child: Material(
      color: Colors.black.withValues(alpha: 0.6),
      shape: const CircleBorder(),
      child: IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        color: Colors.white,
        icon: Icon(icone),
      ),
    ),
  );
}
