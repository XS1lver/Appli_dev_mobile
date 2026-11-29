import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../partage/services/audio_service.dart';
import 'donnees_manuel.dart';

/// Pad directionnel en croix avec indicateurs de saisie.
///
/// Toutes les dimensions sont proportionnelles à [imageScale] afin de rester
/// cohérentes avec l'image de fond quel que soit l'appareil.
class PadDeverrouillage extends ConsumerWidget {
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
  Widget build(BuildContext context, WidgetRef ref) {
    final tailleCase = 16 * imageScale;
    final tailleBouton = 24 * imageScale;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Cases d'indicateurs : affichent '?' tant que la flèche n'a pas été saisie.
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(longueurCombinaison, (i) {
            final bool saisi = i < saisieEnCours.length;
            return Padding(
              padding: EdgeInsets.symmetric(horizontal: 2.5 * imageScale),
              child: Container(
                width: tailleCase,
                height: tailleCase,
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
                      fontSize: 10 * imageScale,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
        SizedBox(height: 4 * imageScale),
        // Pad directionnel en croix
        _bouton(ref, '↑', Icons.arrow_upward, tailleBouton),
        SizedBox(height: 2 * imageScale),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _bouton(ref, '←', Icons.arrow_back, tailleBouton),
            SizedBox(width: tailleBouton),
            _bouton(ref, '→', Icons.arrow_forward, tailleBouton),
          ],
        ),
        SizedBox(height: 2 * imageScale),
        _bouton(ref, '↓', Icons.arrow_downward, tailleBouton),
      ],
    );
  }

  /// Bouton carré individuel du pavé directionnel (flèche cliquable avec son).
  Widget _bouton(WidgetRef ref, String symbole, IconData icone, double taille) {
    return GestureDetector(
      onTap: () {
        ref.read(audioServiceProvider).jouerBouton();
        onDirection(symbole);
      },
      child: Container(
        width: taille,
        height: taille,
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
          size: taille * 0.58,
        ),
      ),
    );
  }
}