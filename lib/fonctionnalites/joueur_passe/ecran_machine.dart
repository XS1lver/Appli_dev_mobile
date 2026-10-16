import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class EcranMachinePasse extends ConsumerStatefulWidget {
  const EcranMachinePasse({super.key});

  @override
  ConsumerState<EcranMachinePasse> createState() => _EcranMachinePasseState();
}

class _EcranMachinePasseState extends ConsumerState<EcranMachinePasse> {
  // État local pour savoir si un bouton spécifique est activé
  bool _grosBoutonOrangeActif = false;
  List<bool> _interrupteursCarres = List.generate(4, (index) => false);

  void _clicGrosBouton() {
    setState(() {
      _grosBoutonOrangeActif = !_grosBoutonOrangeActif;
    });
    debugPrint("Gros bouton actionné ! État: $_grosBoutonOrangeActif");
  }

  void _clicInterrupteurCarre(int index) {
    setState(() {
      _interrupteursCarres[index] = !_interrupteursCarres[index];
    });
    debugPrint("Interrupteur ${index + 1} actionné !");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        // AspectRatio permet de garder les proportions de ton image
        // (Ajuste le ratio selon les dimensions réelles de image_72133a.png)
        child: AspectRatio(
          aspectRatio: 2 / 3, 
          child: Stack(
            fit: StackFit.expand,
            children: [
              // 1. L'IMAGE DE FOND
              Image.asset(
                'assets/images/machine_passe.png',
                fit: BoxFit.contain,
              ),
              
              // 2. L'ÉCRAN DE DIAGNOSTIC (Superposé sur l'écran noir de l'image)
              Positioned(
                top: MediaQuery.of(context).size.height * 0.1, // Coordonnées à ajuster en tatonnant
                left: MediaQuery.of(context).size.width * 0.2,
                width: 250,
                height: 200,
                child: const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'ERR_CODE: 404',
                      style: TextStyle(
                        color: Colors.redAccent,
                        fontSize: 24,
                        fontFamily: 'Courier',
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              // 3. ZONE CLIQUABLE : Le gros bouton orange en haut à droite
              Positioned(
                top: 50,    // À ajuster selon l'image
                right: 50,  // À ajuster selon l'image
                width: 80,
                height: 80,
                child: _ZoneInteractive(
                  auClic: _clicGrosBouton,
                  // Mets a 'true' pour voir le carré rouge et ajuster tes coordonnées, 
                  // puis 'false' une fois bien placé.
                  modeDebug: true, 
                  // On peut même ajouter une icone par dessus si le bouton est actif
                  child: _grosBoutonOrangeActif 
                      ? Icon(Icons.check_circle, color: Colors.greenAccent.withOpacity(0.8), size: 60)
                      : null,
                ),
              ),

              // 4. ZONES CLIQUABLES : La rangée de 4 interrupteurs gris
              Positioned(
                top: 350,   // À ajuster
                left: 150,  // À ajuster
                width: 250,
                height: 60,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: List.generate(4, (index) {
                    return SizedBox(
                      width: 50,
                      height: 60,
                      child: _ZoneInteractive(
                        auClic: () => _clicInterrupteurCarre(index),
                        modeDebug: true,
                        child: _interrupteursCarres[index]
                            ? Container(color: Colors.green.withOpacity(0.4))
                            : null,
                      ),
                    );
                  }),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Widget réutilisable pour créer des zones transparentes cliquables
class _ZoneInteractive extends StatelessWidget {
  final VoidCallback auClic;
  final bool modeDebug;
  final Widget? child;

  const _ZoneInteractive({
    required this.auClic,
    this.modeDebug = false,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: auClic,
      child: Container(
        // En mode debug, on met un fond rouge semi-transparent pour bien voir où on place la zone.
        // Sinon, c'est totalement transparent.
        color: modeDebug ? Colors.red.withOpacity(0.4) : Colors.transparent,
        child: child,
      ),
    );
  }
}