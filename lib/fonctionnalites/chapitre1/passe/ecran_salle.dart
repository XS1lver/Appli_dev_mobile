import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../noyau/theme/couleurs_epoques.dart';
import '../../../partage/services/audio_service.dart';
import '../../../partage/widgets/chronometre.dart';
import 'ecran_machine.dart';

/// Premier écran du joueur du Passé : vue éloignée de la salle.
///
/// L'image montre la machine au fond de la pièce ; un clic dessus permet de
/// s'en approcher (navigation vers [EcranMachinePasse]).
class EcranSalle extends ConsumerStatefulWidget {
  const EcranSalle({super.key});

  @override
  ConsumerState<EcranSalle> createState() => _EcranSalleState();
}

class _EcranSalleState extends ConsumerState<EcranSalle> {
  // Proportions (largeur / hauteur) de l'image d'origine (572 x 1024 px)
  // pour garder la zone cliquable bien alignée sur tous les écrans.
  static const double _ratioImage = 572 / 1024;

  @override
  void initState() {
    super.initState();
    // Lance la musique de partie + le bruit de fond "vieil ordinateur" dès l'affichage.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref
            .read(audioServiceProvider)
            .demarrerAmbiance(bruitFond: BruitFond.passe);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: fondEcranPasse,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Center(
            child: AspectRatio(
              aspectRatio: _ratioImage,
              child: LayoutBuilder(
                builder: (context, contraintes) {
                  // Dimensions réelles de l'image à l'écran (en pixels).
                  final l = contraintes.maxWidth;
                  final h = contraintes.maxHeight;

                  return Stack(
                    fit: StackFit.expand,
                    children: [
                      // Image de fond de la salle complète.
                      Image.asset(
                        'assets/images/passe/machine_passe_eloignee.jpeg',
                        fit: BoxFit.fill,
                      ),

                      // Zone cliquable placée en % sur la machine au centre.
                      Positioned(
                        left: l * 0.18,
                        top: h * 0.12,
                        width: l * 0.64,
                        height: h * 0.76,
                        child: Semantics(
                          button: true,
                          label: "S'approcher de la machine temporelle",
                          child: ZoneInteractive(
                            auClic: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const EcranMachinePasse(),
                                ),
                              );
                            },
                            modeDebug: false,
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),

          // Bouton retour en haut à gauche pour revenir au menu principal.
          SafeArea(
            child: Align(
              alignment: Alignment.topLeft,
              child: boutonActionEcran(
                tooltip: 'Retour au menu de connexion',
                icone: Icons.arrow_back,
                onPressed: () {
                  ref.read(audioServiceProvider).jouerBouton();
                  if (Navigator.of(context).canPop()) {
                    Navigator.of(context).pop();
                  } else {
                    context.go('/');
                  }
                },
              ),
            ),
          ),

          // Chronomètre partagé
          const SafeArea(
            child: Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: EdgeInsets.only(top: 12),
                child: Chronometre(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
