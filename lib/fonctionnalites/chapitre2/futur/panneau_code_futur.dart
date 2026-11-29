import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../partage/services/audio_service.dart';
import '../constantes_chapitre2.dart';

/// Première phase d'une étape côté Futur : affiche le code à dicter au joueur
/// du Passé, puis le bouton pour confirmer qu'il a bien transmis la notion.
class PanneauCodeFutur extends ConsumerWidget {
  final int etape;
  final int totalEtapes;
  final int nombreErreurs;
  final String code;
  final double scale;
  final VoidCallback onNotionRecue;

  const PanneauCodeFutur({
    super.key,
    required this.etape,
    required this.totalEtapes,
    required this.nombreErreurs,
    required this.code,
    required this.scale,
    required this.onNotionRecue,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DecoratedBox(
      decoration: const BoxDecoration(color: Color(0xEF001015)),
      child: Padding(
        padding: EdgeInsets.all(7 * scale),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'CODE À DICTER AU PASSÉ',
              style: TextStyle(
                color: cyanMachine,
                fontSize: 10 * scale,
                fontWeight: FontWeight.bold,
              ),
            ),
            Center(
              child: Text(
                code,
                key: const ValueKey('code-a-dicter'),
                style: TextStyle(
                  color: cyanMachine,
                  fontSize: 22 * scale,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
            ),
            Text(
              'BOÎTE ${etape + 1} / $totalEtapes  •  ERREURS $nombreErreurs',
              style: TextStyle(color: Colors.white70, fontSize: 8 * scale),
            ),
            SizedBox(
              width: double.infinity,
              height: 25 * scale,
              child: Material(
                color: cyanMachine,
                child: InkWell(
                  key: const ValueKey('notion-recue'),
                  onTap: () {
                    ref.read(audioServiceProvider).jouerBouton();
                    onNotionRecue();
                  },
                  child: Center(
                    child: Text(
                      'J\u2019AI REÇU LA NOTION DU PASSÉ',
                      maxLines: 1,
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 9 * scale,
                        fontWeight: FontWeight.bold,
                      ),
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
