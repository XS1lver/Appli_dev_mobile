import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'panneau_superieur.dart';
import 'panneau_inferieur.dart';

class EcranMachinePasse extends ConsumerStatefulWidget {
  const EcranMachinePasse({super.key});

  @override
  ConsumerState<EcranMachinePasse> createState() => _EcranMachinePasseState();
}

class _EcranMachinePasseState extends ConsumerState<EcranMachinePasse> {
  void _zoomerSurPanneau(Widget ecranPanneau) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => ecranPanneau),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      // Ajout d'une AppBar transparente pour avoir le bouton "Retour" vers la salle
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white, size: 32),
      ),
      extendBodyBehindAppBar: true,
      body: Center(
        child: AspectRatio(
          aspectRatio: 2 / 3, 
          child: LayoutBuilder(
            builder: (context, contraintes) {
              final largeurImage = contraintes.maxWidth;
              final hauteurImage = contraintes.maxHeight;

              return Stack(
                fit: StackFit.expand,
                children: [
                  // L'IMAGE RAPPROCHÉE (L'étape intermédiaire)
                  Image.asset(
                    'assets/images/machine_passe.png',
                    fit: BoxFit.contain, // ou fill
                  ),
                  
                  // ZONE DE ZOOM 1 : Le haut de la machine
                  Positioned(
                    left: largeurImage * 0.1,
                    top: hauteurImage * 0.05,
                    width: largeurImage * 0.8,
                    height: hauteurImage * 0.35,
                    child: ZoneInteractive(
                      auClic: () => _zoomerSurPanneau(const PanneauSuperieur()),
                      modeDebug: false,
                    ),
                  ),

                  // ZONE DE ZOOM 2 : Le bas de la machine
                  Positioned(
                    left: largeurImage * 0.1,
                    top: hauteurImage * 0.45,
                    width: largeurImage * 0.8,
                    height: hauteurImage * 0.45,
                    child: ZoneInteractive(
                      auClic: () => _zoomerSurPanneau(const PanneauInferieur()),
                      modeDebug: false,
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

/// Widget réutilisable exporté pour tous les panneaux
class ZoneInteractive extends StatelessWidget {
  final VoidCallback auClic;
  final bool modeDebug;
  final Widget? child;

  const ZoneInteractive({
    super.key,
    required this.auClic,
    this.modeDebug = false,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: auClic,
      child: Container(
        color: modeDebug ? Colors.red.withOpacity(0.4) : Colors.transparent,
        child: child,
      ),
    );
  }
}