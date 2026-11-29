import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../noyau/theme/couleurs_epoques.dart';
import '../../../partage/services/audio_service.dart';
import '../../../partage/widgets/chronometre.dart';
import 'ecran_machine.dart';

class EcranSalle extends ConsumerStatefulWidget {
  const EcranSalle({super.key});

  @override
  ConsumerState<EcranSalle> createState() => _EcranSalleState();
}

class _EcranSalleState extends ConsumerState<EcranSalle> {
  static const double _ratioImage = 572 / 1024;

  @override
  void initState() {
    super.initState();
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
                  final l = contraintes.maxWidth;
                  final h = contraintes.maxHeight;

                  return Stack(
                    fit: StackFit.expand,
                    children: [
                      // L'IMAGE DE LA SALLE COMPLÈTE
                      Image.asset(
                        'assets/images/passe/machine_passe_eloignee.jpeg',
                        fit: BoxFit.fill,
                      ),

                      // ZONE DE ZOOM UNIQUE : S'approcher de la machine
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

          // Bouton retour au menu principal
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
