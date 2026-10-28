import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'ecran_machine.dart'; // Pour importer ZoneInteractive

class PanneauSuperieur extends ConsumerStatefulWidget {
  const PanneauSuperieur({super.key});

  @override
  ConsumerState<PanneauSuperieur> createState() => _PanneauSuperieurState();
}

class _PanneauSuperieurState extends ConsumerState<PanneauSuperieur> {
  bool _boutonHautActif = false;
  bool _boutonBasActif = false;

  void _clicBoutonHaut() {
    setState(() => _boutonHautActif = !_boutonHautActif);
  }

  void _clicBoutonBas() {
    setState(() => _boutonBasActif = !_boutonBasActif);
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
      extendBodyBehindAppBar: true, // L'image passe sous l'AppBar
      body: LayoutBuilder(
            builder: (context, contraintes) {
              final w = contraintes.maxWidth;
              final h = contraintes.maxHeight;

              return Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    'assets/images/passe/machine_passe_zoom_haut_v2.png',
                    fit: BoxFit.contain,
                  ),
                  
                  // L'ÉCRAN DE DIAGNOSTIC
                  Positioned(
                    left: w * 0.2,
                    top: h * 0.2,
                    width: w * 0.5,
                    height: h * 0.6,
                    child: const Center(
                      child: Text(
                        'ERR_CODE: 404',
                        style: TextStyle(
                          color: Colors.redAccent,
                          fontSize: 28,
                          fontFamily: 'Courier',
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                  // BOUTON ORANGE HAUT
                  Positioned(
                    left: w * 0.72,
                    top: h * 0.36,
                    width: w * 0.2,
                    height: h * 0.10,
                    child: ZoneInteractive(
                      auClic: _clicBoutonHaut,
                      modeDebug: true, // À calibrer
                      child: _boutonHautActif 
                          ? const Icon(Icons.power_settings_new, color: Colors.greenAccent, size: 40)
                          : null,
                    ),
                  ),

                  // BOUTON ORANGE BAS
                  Positioned(
                    left: w * 0.72,
                    top: h * 0.47,
                    width: w * 0.2,
                    height: h * 0.10,
                    child: ZoneInteractive(
                      auClic: _clicBoutonBas,
                      modeDebug: true, // À calibrer
                      child: _boutonBasActif 
                          ? const Icon(Icons.power_settings_new, color: Colors.greenAccent, size: 40)
                          : null,
                    ),
                  ),
                ],
              );
            },
          ),
        );
  }
}