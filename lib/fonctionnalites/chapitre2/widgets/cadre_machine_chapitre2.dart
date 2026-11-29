import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../noyau/theme/couleurs_epoques.dart';
import '../../../partage/services/audio_service.dart';
import '../../../partage/widgets/chronometre.dart';
import '../constantes_chapitre2.dart';

/// Écran de chargement ou d'erreur affiché avant la disponibilité des questions.
class EcranChargementChapitre2 extends ConsumerWidget {
  final bool chargement;
  final String? erreur;
  final Color couleurFond;
  final VoidCallback onReessayer;

  const EcranChargementChapitre2({
    super.key,
    required this.chargement,
    required this.erreur,
    required this.couleurFond,
    required this.onReessayer,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: couleurFond,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (chargement)
                const CircularProgressIndicator()
              else ...[
                Text(
                  'Questions indisponibles${erreur == null ? '' : '\n$erreur'}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: texteSurFondEpoque),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () {
                    ref.read(audioServiceProvider).jouerBouton();
                    onReessayer();
                  },
                  icon: const Icon(Icons.refresh),
                  label: const Text('Réessayer'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Gabarit commun aux écrans Passé et Futur du chapitre 2 (image zoomée,
/// zone d'interface positionnée, bouton retour, chronomètre et réinitialisation).
class CadreMachineChapitre2 extends ConsumerWidget {
  final double largeurImage;
  final double hauteurImage;
  final double zoom;
  final String cheminImage;
  final Color couleurFond;
  final Rect Function(double imageWidth, double imageHeight, double imageScale)
  zoneEcran;
  final double Function(double imageScale) paddingZone;
  final bool partieTerminee;
  final bool scoreEnvoiTermine;
  final int resetCompteur;
  final VoidCallback onReinitialiser;
  final Widget Function(double uiScale) builderEcran;

  const CadreMachineChapitre2({
    super.key,
    required this.largeurImage,
    required this.hauteurImage,
    required this.zoom,
    required this.cheminImage,
    required this.couleurFond,
    required this.zoneEcran,
    required this.paddingZone,
    required this.partieTerminee,
    required this.scoreEnvoiTermine,
    required this.resetCompteur,
    required this.onReinitialiser,
    required this.builderEcran,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: couleurFond,
      body: LayoutBuilder(
        builder: (context, constraints) {
          // Calcule le facteur d'échelle pour que l'image tienne dans l'écran sans déformation.
          final imageScale = math.min(
            constraints.maxWidth / largeurImage,
            constraints.maxHeight / hauteurImage,
          );
          final imageWidth = largeurImage * imageScale;
          final imageHeight = hauteurImage * imageScale;
          // Échelle utilisée pour adapter les polices dans le petit écran de la machine.
          final uiScale = (imageScale * zoom).clamp(0.55, 1.0).toDouble();
          // Coordonnées de la zone où l'on incruste l'interface Flutter sur l'image.
          final rect = zoneEcran(imageWidth, imageHeight, imageScale);

          return Stack(
            fit: StackFit.expand,
            children: [
              Center(
                // Zoome sur la machine pour rapprocher l'écran du joueur.
                child: Transform.scale(
                  scale: zoom,
                  child: SizedBox(
                    width: imageWidth,
                    height: imageHeight,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.asset(cheminImage, fit: BoxFit.fill),
                        // Interface interactive placée exactement dans l'écran dessiné.
                        Positioned(
                          left: rect.left,
                          top: rect.top,
                          width: rect.width,
                          height: rect.height,
                          child: Padding(
                            padding: EdgeInsets.all(paddingZone(imageScale)),
                            child: builderEcran(uiScale),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              // Bouton retour en haut à gauche (verrouillé pendant l'envoi final du score).
              SafeArea(
                child: Align(
                  alignment: Alignment.topLeft,
                  child: machineAction(
                    tooltip: 'Retour au menu',
                    icone: Icons.arrow_back,
                    onPressed: partieTerminee && !scoreEnvoiTermine
                        ? null
                        : () {
                            ref.read(audioServiceProvider).jouerBouton();
                            context.go('/');
                          },
                  ),
                ),
              ),
              // Chronomètre partagé en haut au centre (se fige une fois la partie finie).
              SafeArea(
                child: Align(
                  alignment: Alignment.topCenter,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Chronometre(
                      key: ValueKey(resetCompteur),
                      actif: !partieTerminee,
                    ),
                  ),
                ),
              ),
              // Bouton en haut à droite pour recommencer le Chapitre 2 depuis zéro.
              SafeArea(
                child: Align(
                  alignment: Alignment.topRight,
                  child: machineAction(
                    tooltip: 'Réinitialiser mon parcours',
                    icone: Icons.restart_alt,
                    onPressed: () {
                      ref.read(audioServiceProvider).jouerBouton();
                      onReinitialiser();
                    },
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
