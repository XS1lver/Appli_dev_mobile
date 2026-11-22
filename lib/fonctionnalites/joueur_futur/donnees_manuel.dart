import 'package:flutter/material.dart';

/// Couleur thématique de l'écran de la machine du futur.
const Color bleuEcranFutur = Color(0xFF35D8F2);

/// Contenu textuel de chaque page du manuel de démarrage.
const List<String> pagesManuel = [
  'UNITÉ M-04 — MANUEL DE SERVICE\nProcédure locale de remise en route.',
  '01 — ALIMENTATION\nSur le bord supérieur du panneau inférieur, dans le bloc de gauche, activez les deux interrupteurs de gauche à droite. L\'écran de diagnostic est sur le panneau supérieur.',
  '02 — CALIBRATION\nDans le bloc des six molettes rondes en bas à gauche, activez la première puis la troisième molette de la rangée du haut.',
  '03 — VALIDATION\nSur le clavier rectangulaire en bas à droite, activez la première puis la dernière touche de la rangée supérieure.',
  'FIN DE PROCÉDURE\nLe code M-04 OK confirme le démarrage. Toute commande inattendue remet les commandes au repos : recommencez à la page 02.',
];

/// Combinaisons directionnelles attendues pour déverrouiller chaque page.
/// Index 0 → déverrouille la page 2 (index 1 de [pagesManuel]), etc.
const List<List<String>> combinaisonsPages = [
  ['↑', '↑', '↓'], // Pour déverrouiller page 2
  ['←', '→', '←'], // Pour déverrouiller page 3
  ['↓', '↑', '↓'], // Pour déverrouiller page 4
  ['→', '→', '↑'], // Pour déverrouiller page 5
];