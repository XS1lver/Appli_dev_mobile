import 'package:flutter/material.dart';

import '../../noyau/theme/couleurs_epoques.dart';

// Réexporte les deux couleurs principales (cyan et orange) pour les écrans du Chapitre 2.
export '../../noyau/theme/couleurs_epoques.dart'
    show cyanMachine, orangeMachine;

/// Affiche un texte qui rétrécit automatiquement s'il risque de dépasser
/// la petite zone d'écran dessinée sur l'image de la machine.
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

/// Bouton circulaire sombre utilisé en haut de l'écran (retour, réinitialiser).
Widget machineAction({
  required String tooltip,
  required IconData icone,
  required VoidCallback? onPressed,
}) => boutonActionEcran(tooltip: tooltip, icone: icone, onPressed: onPressed);
