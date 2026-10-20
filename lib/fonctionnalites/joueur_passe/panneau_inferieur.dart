import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'ecran_machine.dart';

class PanneauInferieur extends ConsumerStatefulWidget {
  const PanneauInferieur({super.key});

  @override
  ConsumerState<PanneauInferieur> createState() => _PanneauInferieurState();
}

class _PanneauInferieurState extends ConsumerState<PanneauInferieur> {
  // Liste d'états pour les 4 gros interrupteurs du haut par exemple
  final List<bool> _interrupteurs = List.generate(4, (index) => false);

  void _clicInterrupteur(int index) {
    setState(() {
      _interrupteurs[index] = !_interrupteurs[index];
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      extendBodyBehindAppBar: true,
      body: Center(
        child: AspectRatio(
          aspectRatio: 1.0, 
          child: LayoutBuilder(
            builder: (context, contraintes) {
              final w = contraintes.maxWidth;
              final h = contraintes.maxHeight;

              return Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    'assets/images/machine_passe_bas_zoom.jpg',
                    fit: BoxFit.contain,
                  ),
                  
                  // RANGÉE DE 4 INTERRUPTEURS
                  Positioned(
                    left: w * 0.45,
                    top: h * 0.15,
                    width: w * 0.45,
                    height: h * 0.15,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: List.generate(4, (index) {
                        return SizedBox(
                          width: w * 0.08,
                          child: ZoneInteractive(
                            auClic: () => _clicInterrupteur(index),
                            modeDebug: true, // À calibrer
                            child: _interrupteurs[index]
                                ? Container(color: Colors.green.withOpacity(0.4))
                                : null,
                          ),
                        );
                      }),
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