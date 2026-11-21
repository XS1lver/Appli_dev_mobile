import 'package:flutter/material.dart';

import 'donnees_manuel.dart';

/// Pad directionnel en croix avec indicateurs de saisie.
///
/// Affiche les emplacements de la combinaison (remplis au fur et à mesure)
/// et quatre boutons directionnels (↑ ↓ ← →).
class PadDeverrouillage extends StatelessWidget {
  /// Nombre total de directions attendues dans la combinaison.
  final int longueurCombinaison;

  /// Directions déjà saisies par le joueur.
  final List<String> saisieEnCours;

  /// Callback déclenché quand le joueur appuie sur une direction.
  final ValueChanged<String> onDirection;

  /// Échelle de l'image, utilisée pour adapter les tailles.
  final double imageScale;

  const PadDeverrouillage({
    super.key,
    required this.longueurCombinaison,
    required this.saisieEnCours,
    required this.onDirection,
    required this.imageScale,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Indicateurs de saisie
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(longueurCombinaison, (i) {
            final bool saisi = i < saisieEnCours.length;
            return Padding(
              padding: EdgeInsets.symmetric(horizontal: 3 * imageScale),
              child: Container(
                width: 18 * imageScale,
                height: 18 * imageScale,
                decoration: BoxDecoration(
                  border: Border.all(
                    color: saisi
                        ? Colors.greenAccent
                        : bleuEcranFutur.withValues(alpha: 0.4),
                    width: 1.5,
                  ),
                  borderRadius: BorderRadius.circular(4 * imageScale),
                  color: saisi
                      ? Colors.greenAccent.withValues(alpha: 0.15)
                      : Colors.transparent,
                ),
                child: Center(
                  child: Text(
                    saisi ? saisieEnCours[i] : '?',
                    style: TextStyle(
                      color: saisi
                          ? Colors.greenAccent
                          : bleuEcranFutur.withValues(alpha: 0.3),
                      fontSize: 11 * imageScale,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
        SizedBox(height: 6 * imageScale),
        // Pad directionnel en croix
        _bouton('↑', Icons.arrow_upward),
        SizedBox(height: 2 * imageScale),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _bouton('←', Icons.arrow_back),
            SizedBox(width: 28 * imageScale),
            _bouton('→', Icons.arrow_forward),
          ],
        ),
        SizedBox(height: 2 * imageScale),
        _bouton('↓', Icons.arrow_downward),
      ],
    );
  }

  Widget _bouton(String symbole, IconData icone) {
    return GestureDetector(
      onTap: () => onDirection(symbole),
      child: Container(
        width: 28 * imageScale,
        height: 28 * imageScale,
        decoration: BoxDecoration(
          border: Border.all(
            color: bleuEcranFutur.withValues(alpha: 0.5),
            width: 1,
          ),
          borderRadius: BorderRadius.circular(4 * imageScale),
          color: bleuEcranFutur.withValues(alpha: 0.08),
        ),
        child: Icon(
          icone,
          color: bleuEcranFutur,
          size: 16 * imageScale,
        ),
      ),
    );
  }
}
