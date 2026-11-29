import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../noyau/theme/couleurs_epoques.dart';
import '../../../partage/services/audio_service.dart';
import '../../../partage/widgets/chronometre.dart';
import 'ecran_zoom_machine.dart';

/// Écran principal du joueur du futur (vue éloignée de la machine).
///
/// Un tap sur la zone centrale ouvre [EcranZoomMachine].
class EcranMachineFutur extends ConsumerStatefulWidget {
  const EcranMachineFutur({super.key});

  @override
  ConsumerState<EcranMachineFutur> createState() => _EcranMachineFuturState();
}

class _EcranMachineFuturState extends ConsumerState<EcranMachineFutur> {
  @override
  void initState() {
    super.initState();
    // Lance la musique de partie + le bruit de fond "serveurs" dès l'entrée dans le Futur.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref
            .read(audioServiceProvider)
            .demarrerAmbiance(bruitFond: BruitFond.futur);
      }
    });
  }

  /// Ouvre la vue zoomée sur le terminal de la machine.
  void _zoomerSurPanneau(Widget ecranPanneau) {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (context) => ecranPanneau));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: fondEcranFutur,
      body: LayoutBuilder(
        builder: (context, constraints) => Stack(
          fit: StackFit.expand,
          children: [
            // Image de la salle du futur en arrière-plan.
            Image.asset(
              'assets/images/futur/machine_futur_eloignee_v2.png',
              fit: BoxFit.fill,
            ),
            // Zone cliquable transparente placée par-dessus le serveur au centre.
            Positioned(
              left: constraints.maxWidth * 0.28,
              top: constraints.maxHeight * 0.31,
              width: constraints.maxWidth * 0.44,
              height: constraints.maxHeight * 0.35,
              child: Semantics(
                button: true,
                label: 'Zoomer sur la machine',
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () =>
                      _zoomerSurPanneau(const EcranZoomMachine()),
                  child: const SizedBox.expand(),
                ),
              ),
            ),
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
      ),
    );
  }
}
