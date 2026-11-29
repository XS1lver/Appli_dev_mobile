import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../partage/services/audio_service.dart';
import '../constantes_chapitre2.dart';

/// Écran de fin de chapitre affichant le bilan, la synchronisation du score et
/// le retour au menu principal.
class PanneauFinChapitre2 extends ConsumerWidget {
  final String titre;
  final String? sousTitre;
  final int nombreErreurs;
  final bool scoreEnvoiTermine;
  final bool scoreEnvoiReussi;
  final String? erreurScore;
  final double scale;
  final Color couleurAccent;
  final Color couleurFond;
  final bool afficherErreurEtRetry;
  final VoidCallback onReessayerSync;
  final VoidCallback onRetourMenu;

  const PanneauFinChapitre2({
    super.key,
    required this.titre,
    this.sousTitre,
    required this.nombreErreurs,
    required this.scoreEnvoiTermine,
    required this.scoreEnvoiReussi,
    required this.erreurScore,
    required this.scale,
    required this.couleurAccent,
    required this.couleurFond,
    this.afficherErreurEtRetry = true,
    required this.onReessayerSync,
    required this.onRetourMenu,
  });

  /// Libellé affiché selon l'état d'envoi du temps au serveur.
  String get _statutSync => !scoreEnvoiTermine
      ? 'ENVOI DU TEMPS...'
      : scoreEnvoiReussi
      ? 'TEMPS ENREGISTRÉ'
      : 'TEMPS NON SYNCHRONISÉ';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Le mode compact est utilisé côté Futur où l'écran sur l'image est plus petit.
    final compact = sousTitre != null;
    return DecoratedBox(
      decoration: BoxDecoration(color: couleurFond),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: 12 * scale,
          vertical: 4 * scale,
),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: compact
              ? MainAxisAlignment.spaceBetween
              : MainAxisAlignment.center,
          children: [
            // Bilan différent selon que l'affichage soit compact (Futur) ou standard (Passé).
            if (compact) ...[
              texteAjuste(
                titre,
                textAlign: TextAlign.center,
                alignment: Alignment.center,
                style: TextStyle(
                  color: couleurAccent,
                  fontSize: 10 * scale,
                  fontWeight: FontWeight.bold,
                ),
              ),
              texteAjuste(
                '$sousTitre\nErreurs : $nombreErreurs',
                textAlign: TextAlign.center,
                alignment: Alignment.center,
                style: TextStyle(
                  color: couleurAccent,
                  fontSize: 13 * scale,
                  fontWeight: FontWeight.bold,
                ),
              ),
              texteAjuste(
                _statutSync,
                textAlign: TextAlign.center,
                alignment: Alignment.center,
                style: TextStyle(
                  color: scoreEnvoiReussi ? cyanMachine : Colors.white70,
                  fontSize: 9 * scale,
                ),
              ),
            ] else ...[
              Text(
                titre,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: couleurAccent,
                  fontSize: 13 * scale,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 6 * scale),
              Text(
                'ERREURS COMMISES : $nombreErreurs',
                style: TextStyle(color: Colors.white70, fontSize: 10 * scale),
              ),
              SizedBox(height: 4 * scale),
              Text(
                _statutSync,
                style: TextStyle(
                  color: scoreEnvoiReussi ? cyanMachine : Colors.white70,
                  fontSize: 9 * scale,
                ),
              ),
            ],
            if (afficherErreurEtRetry &&
                !scoreEnvoiReussi &&
                erreurScore != null)
              texteAjuste(
                erreurScore!,
                textAlign: TextAlign.center,
                alignment: Alignment.center,
                style: TextStyle(color: Colors.redAccent, fontSize: 7 * scale),
              ),
            if (afficherErreurEtRetry && scoreEnvoiTermine && !scoreEnvoiReussi)
              SizedBox(
                width: double.infinity,
                height: 24 * scale,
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
            if (!compact) SizedBox(height: 12 * scale),
            SizedBox(
              width: double.infinity,
              height: (compact ? 26 : 30) * scale,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: couleurAccent,
                  foregroundColor: Colors.black,
                  padding: EdgeInsets.zero,
                ),
                onPressed: scoreEnvoiTermine
                    ? () {
                        ref.read(audioServiceProvider).jouerBouton();
                        onRetourMenu();
                      }
                    : null,
                child: Text(
                  'RETOUR AU MENU PRINCIPAL',
                  style: TextStyle(
                    fontSize: 9 * scale,
                    fontWeight: FontWeight.bold,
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
