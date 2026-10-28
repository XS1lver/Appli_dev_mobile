import 'package:flutter/material.dart';
import 'ecran_machine.dart'; // Pour utiliser EcranMachinePasse et ZoneInteractive

class EcranSalle extends StatelessWidget {
  const EcranSalle({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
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
                  fit: BoxFit.cover, // Ajuste selon tes besoins (cover ou contain)
                ),
                
                // ZONE DE ZOOM UNIQUE : S'approcher de la machine
                Positioned(
                  left: l * 0.2, // À ajuster pour englober la machine sur l'image
                  top: h * 0.1,
                  width: l * 0.6,
                  height: h * 0.8,
                  child: ZoneInteractive(
                    auClic: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (context) => const EcranMachinePasse()),
                      );
                    },
                    modeDebug: true, // Laisse à true pour placer ta zone de clic, puis remets à false
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}