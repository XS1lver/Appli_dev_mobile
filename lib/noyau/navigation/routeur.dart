import 'package:go_router/go_router.dart';

import '../../fonctionnalites/connexion/presentation/ecran_connexion.dart';
import '../../fonctionnalites/chapitre1/ecrans_chapitre1.dart';
import '../../fonctionnalites/chapitre2/ecrans_chapitre2.dart';

/// Carte des pages principales de l'application (menu, Chapitre 1 et Chapitre 2).
///
/// Permet de passer d'un écran à un autre avec `context.go('/...')`.
final configurationRouteur = GoRouter(
  initialLocation: '/',
  routes: [
    // Menu principal (saisie du pseudo, choix du rôle, classement).
    GoRoute(path: '/', builder: (context, state) => const EcranConnexion()),
    // Chapitre 1 : vue de départ selon l'époque choisie.
    GoRoute(path: '/passe', builder: (context, state) => const EcranSalle()),
    GoRoute(
      path: '/futur',
      builder: (context, state) => const EcranMachineFutur(),
    ),
    // Chapitre 2 : suite du jeu après la vidéo de transition.
    GoRoute(
      path: '/chapitre2/passe',
      builder: (context, state) => const EcranChapitre2Passe(),
    ),
    GoRoute(
      path: '/chapitre2/futur',
      builder: (context, state) => const EcranChapitre2Futur(),
    ),
  ],
);
