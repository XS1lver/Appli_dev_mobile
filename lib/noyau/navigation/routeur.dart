import 'package:go_router/go_router.dart';

// TODO: Ajuste les imports selon le nom de ton projet
import '../../fonctionnalites/connexion/presentation/ecran_connexion.dart';
import '../../fonctionnalites/chapitre1/ecrans_chapitre1.dart';
import '../../fonctionnalites/chapitre2/ecrans_chapitre2.dart';

final configurationRouteur = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (context, state) => const EcranConnexion()),
    GoRoute(path: '/passe', builder: (context, state) => const EcranSalle()),
    GoRoute(
      path: '/futur',
      builder: (context, state) => const EcranMachineFutur(),
    ),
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
