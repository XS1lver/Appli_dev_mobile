import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../modeles/scenario_demarrage.dart';
import '../../../noyau/theme/couleurs_epoques.dart';
import '../../../partage/services/audio_service.dart';
import '../../../partage/widgets/chronometre.dart';
import '../../../partage/widgets/ecran_crash_transition.dart';
import 'panneau_inferieur.dart';

/// Zoom sur l'écran de diagnostic en haut de la machine du Passé.
///
/// Affiche en direct l'état fourni par [scenarioDemarrageProvider] :
/// code d'erreur, message d'aide, progression, et clé à dicter au Futur.
class PanneauSuperieur extends ConsumerStatefulWidget {
  const PanneauSuperieur({super.key});

  @override
  ConsumerState<PanneauSuperieur> createState() => _PanneauSuperieurState();
}

class _PanneauSuperieurState extends ConsumerState<PanneauSuperieur> {
  // Proportions exactes de l'image `machine_passe_zoom_haut_v2.png`.
  static const double _ratioImage = 941 / 1672;

  /// Écran affiché pendant le téléchargement de la config ou si le serveur ne répond pas.
  Widget _ecranConfiguration(
    BuildContext context,
    WidgetRef ref, {
    String? message,
  }) {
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

  @override
  Widget build(BuildContext context) {
    // On écoute l'état du scénario : dès qu'un bouton change en bas, ici aussi ça se met à jour.
    final scenario = ref.watch(scenarioDemarrageProvider);
    if (scenario.chargement) {
      return _ecranConfiguration(context, ref);
    }
    if (scenario.erreurChargement != null) {
      return _ecranConfiguration(
        context,
        ref,
        message: scenario.erreurChargement,
      );
    }
    final nombreEtapes = ref
        .read(scenarioDemarrageProvider.notifier)
        .nombreEtapes;

    return Scaffold(
      backgroundColor: fondEcranPasse,
      appBar: AppBar(
        backgroundColor: fondAppBarEpoque,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'DIAGNOSTIC SYSTÈME',
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: Colors.white70,
            fontSize: 14,
            letterSpacing: 1.5,
          ),
        ),
        actions: [
          const Center(child: Chronometre()),
          // Raccourci pour basculer directement vers le panneau de boutons en bas.
          IconButton(
            tooltip: 'Aller au panneau inférieur (commandes)',
            icon: const Icon(Icons.tune, color: Colors.white),
            onPressed: () {
              ref.read(audioServiceProvider).jouerBouton();
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(
                  builder: (context) => const PanneauInferieur(),
                ),
              );
            },
          ),
        ],
      ),
      extendBodyBehindAppBar: true,
      body: Center(
        child: AspectRatio(
          aspectRatio: _ratioImage,
          child: LayoutBuilder(
            builder: (context, contraintes) {
              final largeurImage = contraintes.maxWidth;
              final hauteurImage = contraintes.maxHeight;
              // Facteur de mise à l'échelle pour que les textes rentrent dans l'écran dessiné.
              final echelle = (largeurImage / 941).clamp(0.4, 1.0);

              final bool estErreur = scenario.code.startsWith('ERR-');
              final bool estTermine = scenario.etape == nombreEtapes;

              return Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    'assets/images/passe/machine_passe_zoom_haut_v2.png',
                    fit: BoxFit.fill,
                  ),
                  // Cadre positionné exactement par-dessus l'écran noir de l'image.
                  Positioned(
                    left: largeurImage * 0.15,
                    top: hauteurImage * 0.35,
                    width: largeurImage * 0.515,
                    height: hauteurImage * 0.265,
                    child: Padding(
                      padding: EdgeInsets.all(12 * echelle),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'DIAGNOSTIC M-04',
                                maxLines: 1,
                                style: TextStyle(
                                  color: const Color(0xFF35D8F2),
                                  fontSize: (22 * echelle).clamp(10.0, 18.0),
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1.0,
                                ),
                              ),
                              Container(
                                width: 8 * echelle,
                                height: 8 * echelle,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: estErreur
                                      ? Colors.redAccent
                                      : (estTermine
                                            ? Colors.greenAccent
                                            : const Color(0xFF35D8F2)),
                                  boxShadow: [
                                    BoxShadow(
                                      color:
                                          (estErreur
                                                  ? Colors.redAccent
                                                  : (estTermine
                                                        ? Colors.greenAccent
                                                        : const Color(
                                                            0xFF35D8F2,
                                                          )))
                                              .withValues(alpha: 0.8),
                                      blurRadius: 4,
                                      spreadRadius: 1,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 4 * echelle),
                          Text(
                            scenario.code,
                            maxLines: 1,
                            style: TextStyle(
                              color: estErreur
                                  ? Colors.redAccent
                                  : (estTermine
                                        ? Colors.greenAccent
                                        : const Color(0xFF35D8F2)),
                              fontSize: (28 * echelle).clamp(13.0, 24.0),
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.5,
                            ),
                          ),
                          SizedBox(height: 3 * echelle),
                          Expanded(
                            child: Text(
                              scenario.message,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: const Color(0xFF35D8F2)
                                    .withValues(alpha: 0.9),
                                fontSize: (19 * echelle).clamp(9.0, 15.0),
                                height: 1.15,
                              ),
                            ),
                          ),
                          Text(
                            '${scenario.etape}/$nombreEtapes  •  ERREURS ${scenario.nombreErreurs}',
                            maxLines: 1,
                            style: TextStyle(
                              color: const Color(0xFF35D8F2)
                                  .withValues(alpha: 0.75),
                              fontSize: (16 * echelle).clamp(8.0, 13.0),
                            ),
                          ),
                          if (scenario.codeDeverrouillage != null)
                            Container(
                              margin: EdgeInsets.only(top: 4 * echelle),
                              padding: EdgeInsets.symmetric(
                                horizontal: 6 * echelle,
                                vertical: 2 * echelle,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.greenAccent.withValues(
                                  alpha: 0.15,
                                ),
                                border: Border.all(
                                  color: Colors.greenAccent,
                                  width: 1.2,
                                ),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'CLÉ FUTUR: ',
                                    style: TextStyle(
                                      color: Colors.greenAccent,
                                      fontSize: (14 * echelle).clamp(8.5, 12.0),
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    scenario.codeDeverrouillage!,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: (16 * echelle).clamp(9.5, 14.0),
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 2.0,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          if (scenario.codeDeverrouillage == null)
                            Text(
                              scenario.dernierEvenement,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: const Color(0xFF35D8F2)
                                    .withValues(alpha: 0.75),
                                fontSize: (14 * echelle).clamp(8.0, 12.0),
                              ),
                            ),
                          // Bouton de lancement du crash si terminé
                          if (estTermine) ...[
                            SizedBox(height: 6 * echelle),
                            SizedBox(
                              width: double.infinity,
                              height: 28 * echelle,
                              child: FilledButton(
                                style: FilledButton.styleFrom(
                                  backgroundColor: Colors.redAccent,
                                  padding: EdgeInsets.zero,
                                ),
                                onPressed: () {
                                  ref.read(audioServiceProvider).jouerBouton();
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          const EcranCrashTransition(
                                            cheminVideo:
                                                'assets/videos/crash_passe.mp4',
                                            routeSuivante: '/chapitre2/passe',
                                          ),
                                    ),
                                  );
                                },
                                child: Text(
                                  'INITIALISER M-04',
                                  style: TextStyle(
                                    fontSize: (14 * echelle).clamp(9.0, 12.0),
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
