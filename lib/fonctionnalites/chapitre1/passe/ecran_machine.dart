import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../noyau/theme/couleurs_epoques.dart';
import '../../../partage/services/audio_service.dart';
import '../../../partage/widgets/chronometre.dart';
import 'panneau_superieur.dart';
import 'panneau_inferieur.dart';

/// Vue rapprochée de la machine du Passé (UNITÉ M-04).
///
/// Elle est découpée en deux grandes zones cliquables :
/// - en haut : zoom sur l'écran de diagnostic ([PanneauSuperieur]),
/// - en bas : zoom sur les 38 boutons de commande ([PanneauInferieur]).
class EcranMachinePasse extends ConsumerStatefulWidget {
  const EcranMachinePasse({super.key});

  @override
  ConsumerState<EcranMachinePasse> createState() => _EcranMachinePasseState();
}

class _EcranMachinePasseState extends ConsumerState<EcranMachinePasse> {
  // Proportions exactes de l'image `machine_passe_v2.png` (821 x 1916 px).
  static const double _ratioImage = 821 / 1916;

  /// Ouvre l'écran de zoom demandé (panneau supérieur ou inférieur).
  void _zoomerSurPanneau(Widget ecranPanneau) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => ecranPanneau),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: fondEcranPasse,
      appBar: AppBar(
        backgroundColor: fondAppBarEpoque,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white, size: 28),
        title: const Text(
          'UNITÉ M-04',
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: Colors.white70,
            fontSize: 14,
            letterSpacing: 1.5,
          ),
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 12),
            child: Center(child: Chronometre()),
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

              return Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    'assets/images/passe/machine_passe_v2.png',
                    fit: BoxFit.fill,
                  ),

                  // ZONE DE ZOOM 1 : Le haut de la machine (Diagnostic)
                  Positioned(
                    left: largeurImage * 0.1,
                    top: hauteurImage * 0.05,
                    width: largeurImage * 0.8,
                    height: hauteurImage * 0.35,
                    child: Semantics(
                      button: true,
                      label: 'Zoomer sur le panneau supérieur (diagnostic)',
                      child: ZoneInteractive(
                        auClic: () =>
                            _zoomerSurPanneau(const PanneauSuperieur()),
                      ),
                    ),
                  ),

                  // ZONE DE ZOOM 2 : Le bas de la machine (Commandes)
                  Positioned(
                    left: largeurImage * 0.1,
                    top: hauteurImage * 0.45,
                    width: largeurImage * 0.8,
                    height: hauteurImage * 0.45,
                    child: Semantics(
                      button: true,
                      label: 'Zoomer sur le panneau inférieur (commandes)',
                      child: ZoneInteractive(
                        auClic: () =>
                            _zoomerSurPanneau(const PanneauInferieur()),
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

/// Widget réutilisable pour placer une zone cliquable par-dessus une image.
///
/// Au tap, déclenche une légère vibration (et joue le bruit de bouton si
/// [jouerSon] vaut `true`). Si [modeDebug] vaut `true`, la zone s'affiche
/// en rouge transparent pour vérifier sa position pendant le développement.
class ZoneInteractive extends ConsumerStatefulWidget {
  final VoidCallback auClic;
  final bool modeDebug;
  final bool jouerSon;
  final Widget? child;

  const ZoneInteractive({
    super.key,
    required this.auClic,
    this.modeDebug = false,
    this.jouerSon = false,
    this.child,
  });

  @override
  ConsumerState<ZoneInteractive> createState() => _ZoneInteractiveState();
}

class _ZoneInteractiveState extends ConsumerState<ZoneInteractive> {
  void _gererTap() {
    HapticFeedback.lightImpact();
    if (widget.jouerSon) {
      ref.read(audioServiceProvider).jouerBouton();
    }
    widget.auClic();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _gererTap,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Fond de debug (rouge semi-transparent)
          if (widget.modeDebug)
            Container(color: Colors.red.withValues(alpha: 0.4)),
          // État actif (overlay vert, etc.) passé en child
          if (widget.child != null) widget.child!,
        ],
      ),
    );
  }
}
