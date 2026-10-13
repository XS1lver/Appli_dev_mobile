import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'noyau/navigation/routeur.dart';

void main() {
  // Lance l'application
  runApp(const ProviderScope(child: JeuAsymetriqueApp()));
}

class JeuAsymetriqueApp extends StatelessWidget {
  const JeuAsymetriqueApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Protocole Temporel',
      // Retire le petit bandeau "DEBUG" en haut à droite
      debugShowCheckedModeBanner: false, 
      
      // Configuration d'un thème global pour le jeu
      theme: ThemeData(
        brightness: Brightness.dark, // Thème sombre par défaut
        scaffoldBackgroundColor: const Color(0xFF121212), // Gris très foncé
        colorSchemeSeed: Colors.blue, // Couleur d'accentuation de base
        useMaterial3: true,
        fontFamily: 'Courier', // Optionnel : une police style terminal donne un super effet !
      ),
      // C'est ici que la magie opère : on définit notre écran comme page d'accueil
      routerConfig: configurationRouteur, // Utilisation du routeur pour gérer la navigation
    );
  }
}