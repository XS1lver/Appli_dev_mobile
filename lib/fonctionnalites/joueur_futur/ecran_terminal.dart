import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class EcranMachineFutur extends ConsumerStatefulWidget {
  const EcranMachineFutur({super.key});

  @override
  ConsumerState<EcranMachineFutur> createState() => _EcranMachineFuturState();
}

class _EcranMachineFuturState extends ConsumerState<EcranMachineFutur> {
  // État local pour savoir si un bouton spécifique est activé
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
                'assets/images/machine_futur.png',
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

            ],
          ),
        ),
      ),
    );
  }
}