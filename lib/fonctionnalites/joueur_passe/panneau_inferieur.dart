import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../partage/modeles/scenario_demarrage.dart';
import 'ecran_machine.dart';

class PanneauInferieur extends ConsumerStatefulWidget {
  const PanneauInferieur({super.key});

  @override
  ConsumerState<PanneauInferieur> createState() => _PanneauInferieurState();
}

class _PanneauInferieurState extends ConsumerState<PanneauInferieur> {
  void _manipulerBouton(int index) {
    ref.read(scenarioDemarrageProvider.notifier).manipulerBouton(index);
  }

  List<Widget> _grilleBoutons(
    double largeur,
    double hauteur, {
    required double gauche,
    required double haut,
    required double largeurGrille,
    required double hauteurGrille,
    required int colonnes,
    required int lignes,
    required int premierIndex,
    required List<bool> etatsBoutons,
    double decalageX = 0,
    double decalageY = 0,
    double reductionZone = 1,
  }) {
    final largeurBouton = largeur * largeurGrille / colonnes;
    final hauteurBouton = hauteur * hauteurGrille / lignes;
    final largeurZone = largeurBouton * reductionZone;
    final hauteurZone = hauteurBouton * reductionZone;

    return List.generate(colonnes * lignes, (decalage) {
      final colonne = decalage % colonnes;
      final ligne = decalage ~/ colonnes;
      final index = premierIndex + decalage;

      return Positioned(
        left:
            decalageX +
            largeur * gauche +
            colonne * largeurBouton +
            (largeurBouton - largeurZone) / 2,
        top:
            decalageY +
            hauteur * haut +
            ligne * hauteurBouton +
            (hauteurBouton - hauteurZone) / 2,
        width: largeurZone,
        height: hauteurZone,
        child: ZoneInteractive(
          auClic: () => _manipulerBouton(index),
          child: etatsBoutons[index]
              ? Container(color: Colors.green.withOpacity(0.45))
              : null,
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final etatsBoutons = ref.watch(scenarioDemarrageProvider).boutonsActifs;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      extendBodyBehindAppBar: true,
      body: Center(
        child: LayoutBuilder(
          builder: (context, contraintes) {
            final w = contraintes.maxWidth;
            final h = contraintes.maxHeight;
            const ratioImage = 841 / 1870;
            final largeurImage = w < h * ratioImage ? w : h * ratioImage;
            final hauteurImage = largeurImage / ratioImage;
            final decalageImageX = (w - largeurImage) / 2;
            final decalageImageY = (h - hauteurImage) / 2;

            return Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  'assets/images/passe/machine_passe_zoom_bas_v2.png',
                  fit: BoxFit.contain,
                ),

                // RANGÉE DE 2 INTERRUPTEURS
                Positioned(
                  left: w * 0.585,
                  top: h * 0.412,
                  height: h * 0.04,
                  child: Row(
                    //mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: List.generate(2, (index) {
                      return SizedBox(
                        width: w * 0.06,
                        child: ZoneInteractive(
                          auClic: () => _manipulerBouton(index),
                          child: etatsBoutons[index]
                              ? Container(color: Colors.green.withOpacity(0.45))
                              : null,
                        ),
                      );
                    }),
                  ),
                ),

                Positioned(
                  left: w * 0.73,
                  top: h * 0.412,
                  height: h * 0.04,
                  child: Row(
                    //mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: List.generate(2, (index) {
                      final indexInterrupteur = index + 2;
                      return SizedBox(
                        width: w * 0.06,
                        child: ZoneInteractive(
                          auClic: () => _manipulerBouton(indexInterrupteur),
                          child: etatsBoutons[indexInterrupteur]
                              ? Container(color: Colors.green.withOpacity(0.45))
                              : null,
                        ),
                      );
                    }),
                  ),
                ),
                ..._grilleBoutons(
                  w,
                  h,
                  gauche: 0.16,
                  haut: 0.49,
                  largeurGrille: 0.32,
                  hauteurGrille: 0.12,
                  colonnes: 4,
                  lignes: 3,
                  premierIndex: 4,
                  etatsBoutons: etatsBoutons,
                ),
                ..._grilleBoutons(
                  largeurImage,
                  hauteurImage,
                  gauche: 0.16,
                  haut: 0.64,
                  largeurGrille: 0.30,
                  hauteurGrille: 0.12,
                  colonnes: 3,
                  lignes: 2,
                  premierIndex: 16,
                  etatsBoutons: etatsBoutons,
                  decalageX: decalageImageX,
                  decalageY: decalageImageY,
                  reductionZone: 0.68,
                ),
                ..._grilleBoutons(
                  w,
                  h,
                  gauche: 0.51,
                  haut: 0.54,
                  largeurGrille: 0.19,
                  hauteurGrille: 0.035,
                  colonnes: 3,
                  lignes: 1,
                  premierIndex: 22,
                  etatsBoutons: etatsBoutons,
                ),
                ..._grilleBoutons(
                  w,
                  h,
                  gauche: 0.715,
                  haut: 0.54,
                  largeurGrille: 0.19,
                  hauteurGrille: 0.035,
                  colonnes: 3,
                  lignes: 1,
                  premierIndex: 25,
                  etatsBoutons: etatsBoutons,
                ),
                ..._grilleBoutons(
                  largeurImage,
                  hauteurImage,
                  gauche: 0.53,
                  haut: 0.653,
                  largeurGrille: 0.36,
                  hauteurGrille: 0.07,
                  colonnes: 5,
                  lignes: 2,
                  premierIndex: 28,
                  etatsBoutons: etatsBoutons,
                  decalageX: decalageImageX,
                  decalageY: decalageImageY,
                  reductionZone: 0.72,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
