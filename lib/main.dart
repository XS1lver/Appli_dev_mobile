import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'noyau/navigation/routeur.dart';
import 'partage/services/audio_service.dart';

void main() {
  // Lance l'application
  runApp(const ProviderScope(child: JeuAsymetriqueApp()));
}

class JeuAsymetriqueApp extends ConsumerStatefulWidget {
  const JeuAsymetriqueApp({super.key});

  @override
  ConsumerState<JeuAsymetriqueApp> createState() => _JeuAsymetriqueAppState();
}

class _JeuAsymetriqueAppState extends ConsumerState<JeuAsymetriqueApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final audio = ref.read(audioServiceProvider);
    if (state == AppLifecycleState.paused || state == AppLifecycleState.hidden) {
      audio.mettreEnPause();
    } else if (state == AppLifecycleState.resumed) {
      audio.reprendre();
    }
  }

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
