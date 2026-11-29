import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'noyau/navigation/routeur.dart';
import 'partage/services/audio_service.dart';

/// Point d'entrée de l'application Flutter.
void main() {
  // ProviderScope active Riverpod dans toute l'application pour partager l'état
  // (audio, progression du chapitre 1, etc.) entre les écrans.
  runApp(const ProviderScope(child: JeuAsymetriqueApp()));
}

/// Widget racine qui configure le thème, le routeur et la mise en pause audio
/// lorsque l'utilisateur met l'application en arrière-plan.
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
    // On s'abonne aux changements d'état du téléphone (arrière-plan / retour).
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Coupe les sons si l'appli passe en arrière-plan et les relance au retour.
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
      // Retire le petit bandeau "DEBUG" en haut à droite.
      debugShowCheckedModeBanner: false,

      // Thème global sombre avec police monospace façon terminal.
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF121212),
        colorSchemeSeed: Colors.blue,
        useMaterial3: true,
        fontFamily: 'Courier',
      ),
      // Branché sur GoRouter pour naviguer entre menu, Chapitre 1 et Chapitre 2.
      routerConfig: configurationRouteur,
    );
  }
}
