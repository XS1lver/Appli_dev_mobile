import 'package:flutter/material.dart';

/// Couleur d'accent cyan des terminaux et interfaces du Futur.
const cyanMachine = Color(0xFF55E7F5);

/// Couleur d'accent orange/ambre des modules mécaniques du Passé.
const orangeMachine = Color(0xFFFFA849);

/// Beige patiné assorti aux parois industrielles des scènes du Passé.
const fondEcranPasse = Color(0xFFBFB29B);

/// Blanc bleuté froid assorti aux panneaux de laboratoire des scènes du Futur.
const fondEcranFutur = Color(0xFFE4EEF6);

/// Couleur de texte sombre lisible sur les fonds clairs du Passé et du Futur.
const texteSurFondEpoque = Color(0xFF1F242B);

/// Fond semi-transparent utilisé pour les barres d'app sur fond clair.
final fondAppBarEpoque = Colors.black.withValues(alpha: 0.45);

/// Bouton d'action circulaire sombre garantissant le contraste sur fond clair.
Widget boutonActionEcran({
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
