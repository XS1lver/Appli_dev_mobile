import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../partage/services/audio_service.dart';
import '../constantes_chapitre2.dart';
import '../modeles/scenario_objet.dart';

/// Affiche la notion débloquée dans un tiroir (titre + explication théorique)
/// afin que le joueur du Passé puisse la dicter à l'oral au joueur du Futur.
class PanneauConceptPasse extends ConsumerWidget {
  final int etape;
  final int totalEtapes;
  final ConceptObjet concept;
  final double scale;
  final bool scoreEnvoiTermine;
  final bool scoreEnvoiReussi;
  final String? erreurScore;
  final VoidCallback onReessayerSync;
  final VoidCallback onTransmettre;

  const PanneauConceptPasse({
    super.key,
    required this.etape,
    required this.totalEtapes,
    required this.concept,
    required this.scale,
    required this.scoreEnvoiTermine,
    required this.scoreEnvoiReussi,
    required this.erreurScore,
    required this.onReessayerSync,
    required this.onTransmettre,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DecoratedBox(
      decoration: const BoxDecoration(color: Color(0xE9000B0D)),
      child: Padding(
        padding: EdgeInsets.all(9 * scale),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 12 * scale,
              child: texteAjuste(
                'TIROIR ${etape + 1} OUVERT  /  À TRANSMETTRE ORALEMENT',
                style: TextStyle(
                  color: orangeMachine,
                  fontSize: 9 * scale,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            SizedBox(height: 4 * scale),
            SizedBox(
              height: 24 * scale,
              child: texteAjuste(
                concept.titre,
                style: TextStyle(
                  color: cyanMachine,
                  fontSize: 18 * scale,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            SizedBox(height: 5 * scale),
            Expanded(
              child: SingleChildScrollView(
                child: Text(
                  concept.theorie,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12 * scale,
                    height: 1.25,
                  ),
                ),
              ),
            ),
            if (!scoreEnvoiReussi && erreurScore != null)
              SizedBox(
                height: 22 * scale,
                child: texteAjuste(
                  erreurScore!,
                  textAlign: TextAlign.center,
                  alignment: Alignment.center,
                  style: TextStyle(
                    color: Colors.redAccent,
                    fontSize: 7 * scale,
                  ),
                ),
              ),
            if (scoreEnvoiTermine && !scoreEnvoiReussi)
              SizedBox(
                width: double.infinity,
                height: 25 * scale,
                child: OutlinedButton.icon(
                  onPressed: () {
                    ref.read(audioServiceProvider).jouerBouton();
                    onReessayerSync();
                  },
                  icon: const Icon(Icons.refresh, size: 14),
                  label: Text(
                    'RÉESSAYER',
                    style: TextStyle(fontSize: 8 * scale),
                  ),
                ),
              ),
            SizedBox(
              width: double.infinity,
              height: 34 * scale,
              child: FilledButton(
                key: const ValueKey('concept-transmis'),
                style: FilledButton.styleFrom(
                  backgroundColor: orangeMachine,
                  foregroundColor: Colors.black,
                  padding: EdgeInsets.symmetric(horizontal: 5 * scale),
                ),
                onPressed: () {
                  ref.read(audioServiceProvider).jouerBouton();
                  onTransmettre();
                },
                child: SizedBox(
                  height: 22 * scale,
                  child: texteAjuste(
                    etape + 1 == totalEtapes
                        ? 'NOTION TRANSMISE  /  TERMINER'
                        : 'NOTION TRANSMISE  /  TIROIR SUIVANT',
                    textAlign: TextAlign.center,
                    alignment: Alignment.center,
                    style: TextStyle(
                      fontSize: 9 * scale,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
