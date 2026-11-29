import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../modeles/scenario_demarrage.dart';
import '../../../noyau/theme/couleurs_epoques.dart';
import '../../../partage/services/audio_service.dart';
import '../../../partage/widgets/chronometre.dart';
import '../../../partage/widgets/ecran_crash_transition.dart';
import 'ecran_machine.dart';
import 'panneau_superieur.dart';

/// Zoom sur le panneau inférieur de la machine du Passé (les 38 boutons).
///
/// Superpose 7 grilles de boutons invisibles sur l'image dessinée et affiche
/// un voyant vert sur les boutons validés ainsi qu'un petit bandeau de statut en bas.
class PanneauInferieur extends ConsumerStatefulWidget {
  const PanneauInferieur({super.key});

  @override
  ConsumerState<PanneauInferieur> createState() => _PanneauInferieurState();
}

class _PanneauInferieurState extends ConsumerState<PanneauInferieur> {
  /// Ratio largeur/hauteur de l'image source (841 × 1870 px).
  static const double _ratioImage = 841 / 1870;

  /// Transmet l'appui sur le bouton [index] au contrôleur du scénario.
  void _manipulerBouton(int index) {
    ref.read(scenarioDemarrageProvider.notifier).manipulerBouton(index);
  }

  /// Écran affiché pendant le chargement ou si le serveur ne répond pas.
  Widget _ecranConfiguration({String? message}) {
    return Scaffold(
      backgroundColor: fondEcranPasse,
      body: Center(
        child: message == null
            ? const CircularProgressIndicator()
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Configuration indisponible\n$message',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: texteSurFondEpoque),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: () {
                      ref.read(audioServiceProvider).jouerBouton();
                      ref
                          .read(scenarioDemarrageProvider.notifier)
                          .chargerConfiguration();
                    },
                    icon: const Icon(Icons.refresh),
                    label: const Text('Réessayer'),
                  ),
                ],
              ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Génération d'une grille de boutons
  // ---------------------------------------------------------------------------

  /// Génère une grille de zones cliquables positionnées en % sur l'image.
  ///
  /// - [gauche], [haut], [largeurGrille], [hauteurGrille] : position du bloc (de 0 à 1).
  /// - [premierIndex] : numéro du premier bouton dans la liste [etatsBoutons].
  /// - [estRond] : dessine un halo circulaire plutôt qu'un rectangle quand le bouton est actif.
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
    double reductionZone = 1,
    bool estRond = false,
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
            largeur * gauche +
            colonne * largeurBouton +
            (largeurBouton - largeurZone) / 2,
        top:
            hauteur * haut +
            ligne * hauteurBouton +
            (hauteurBouton - hauteurZone) / 2,
        width: largeurZone,
        height: hauteurZone,
        child: ZoneInteractive(
          jouerSon: true,
          auClic: () => _manipulerBouton(index),
          child: etatsBoutons[index]
              ? Container(
                  decoration: BoxDecoration(
                    shape: estRond ? BoxShape.circle : BoxShape.rectangle,
                    borderRadius: estRond ? null : BorderRadius.circular(3),
                    color: const Color(0xFF00E676).withValues(alpha: 0.35),
                    border: Border.all(
                      color: const Color(0xFF00E676),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF00E676).withValues(alpha: 0.45),
                        blurRadius: 4,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                )
              : null,
        ),
      );
    });
  }

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final scenario = ref.watch(scenarioDemarrageProvider);
    if (scenario.chargement) return _ecranConfiguration();
    if (scenario.erreurChargement != null) {
      return _ecranConfiguration(message: scenario.erreurChargement);
    }
    final etatsBoutons = scenario.boutonsActifs;
    final nombreEtapes = ref
        .read(scenarioDemarrageProvider.notifier)
        .nombreEtapes;
    final bool estErreur = scenario.code.startsWith('ERR-');
    final bool estTermine = scenario.etape == nombreEtapes;

    return Scaffold(
      backgroundColor: fondEcranPasse,
      appBar: AppBar(
        backgroundColor: fondAppBarEpoque,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'PANNEAU DE CONTRÔLE',
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: Colors.white70,
            fontSize: 14,
            letterSpacing: 1.5,
          ),
        ),
        actions: [
          const Center(child: Chronometre()),
          // Raccourci pour passer directement à l'écran de diagnostic en haut.
          IconButton(
            tooltip: 'Aller au panneau supérieur (diagnostic)',
            icon: const Icon(Icons.monitor, color: Colors.white),
            onPressed: () {
              ref.read(audioServiceProvider).jouerBouton();
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(
                  builder: (context) => const PanneauSuperieur(),
                ),
              );
            },
          ),
        ],
      ),
      extendBodyBehindAppBar: true,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Center(
            child: AspectRatio(
              aspectRatio: _ratioImage,
              child: LayoutBuilder(
                builder: (context, contraintes) {
                  final w = contraintes.maxWidth;
                  final h = contraintes.maxHeight;

                  return Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(
                        'assets/images/passe/machine_passe_zoom_bas_v2.png',
                        fit: BoxFit.fill,
                      ),
                      // Les 7 blocs de boutons alignés sur les dessins de l'image (index 0 à 37).
                      ..._grilleBoutons(
                        w,
                        h,
                        gauche: 0.585,
                        haut: 0.412,
                        largeurGrille: 0.12,
                        hauteurGrille: 0.04,
                        colonnes: 2,
                        lignes: 1,
                        premierIndex: 0,
                        etatsBoutons: etatsBoutons,
                      ),
                      ..._grilleBoutons(
                        w,
                        h,
                        gauche: 0.73,
                        haut: 0.412,
                        largeurGrille: 0.12,
                        hauteurGrille: 0.04,
                        colonnes: 2,
                        lignes: 1,
                        premierIndex: 2,
                        etatsBoutons: etatsBoutons,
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
                        w,
                        h,
                        gauche: 0.16,
                        haut: 0.64,
                        largeurGrille: 0.30,
                        hauteurGrille: 0.12,
                        colonnes: 3,
                        lignes: 2,
                        premierIndex: 16,
                        etatsBoutons: etatsBoutons,
                        reductionZone: 0.68,
                        estRond: true,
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
                        w,
                        h,
                        gauche: 0.53,
                        haut: 0.653,
                        largeurGrille: 0.36,
                        hauteurGrille: 0.07,
                        colonnes: 5,
                        lignes: 2,
                        premierIndex: 28,
                        etatsBoutons: etatsBoutons,
                        reductionZone: 0.72,
                      ),
                    ],
                  );
                },
              ),
            ),
          ),

          // ── HUD STATUT RAPIDE EN BAS ──
          Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child: SafeArea(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.88),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: estErreur
                        ? Colors.redAccent.withValues(alpha: 0.8)
                        : (estTermine
                              ? Colors.greenAccent.withValues(alpha: 0.8)
                              : const Color(0xFF35D8F2).withValues(alpha: 0.6)),
                    width: 1.2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.6),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Icon(
                          estErreur
                              ? Icons.warning_amber_rounded
                              : (estTermine
                                    ? Icons.check_circle_outline
                                    : Icons.terminal),
                          color: estErreur
                              ? Colors.redAccent
                              : (estTermine
                                    ? Colors.greenAccent
                                    : const Color(0xFF35D8F2)),
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    scenario.code,
                                    style: TextStyle(
                                      color: estErreur
                                          ? Colors.redAccent
                                          : (estTermine
                                                ? Colors.greenAccent
                                                : const Color(0xFF35D8F2)),
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                      letterSpacing: 1.0,
                                    ),
                                  ),
                                  Text(
                                    'Étape ${scenario.etape}/$nombreEtapes',
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                              Text(
                                scenario.message,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (scenario.codeDeverrouillage != null) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.greenAccent.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(
                                color: Colors.greenAccent.withValues(
                                  alpha: 0.6,
                                ),
                              ),
                            ),
                            child: Text(
                              scenario.codeDeverrouillage!,
                              style: const TextStyle(
                                color: Colors.greenAccent,
                                fontWeight: FontWeight.bold,
                                fontSize: 11,
                                letterSpacing: 1.2,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    // Bouton de passage au Chapitre 2 une fois l'étape 6 atteinte
                    if (estTermine) ...[
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: Colors.redAccent,
                            foregroundColor: Colors.white,
                          ),
                          icon: const Icon(Icons.bolt, size: 18),
                          label: const Text(
                            'INITIALISER L\'UNITÉ M-04',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          onPressed: () {
                            ref.read(audioServiceProvider).jouerBouton();
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const EcranCrashTransition(
                                  cheminVideo: 'assets/videos/crash_passe.mp4',
                                  routeSuivante: '/chapitre2/passe',
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
