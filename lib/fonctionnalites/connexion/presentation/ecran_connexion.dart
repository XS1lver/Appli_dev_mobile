import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../chapitre1/modeles/scenario_demarrage.dart';
import '../../../partage/services/audio_service.dart';
import '../../../partage/services/leaderboard_service.dart';
import 'widgets/banniere_reprise_partie.dart';
import 'widgets/panneau_classement.dart';
import 'widgets/panneau_menu.dart';
import 'widgets/section_selection_role.dart';

/// Écran du menu principal affiché au démarrage de l'application (`/`).
///
/// Permet de :
/// - saisir son pseudonyme,
/// - reprendre une partie déjà commencée si elle existe,
/// - choisir son camp (Le Passé ou Le Futur) pour démarrer au Chapitre 1,
/// - consulter le classement des meilleurs temps.
class EcranConnexion extends ConsumerStatefulWidget {
  const EcranConnexion({super.key});

  @override
  ConsumerState<EcranConnexion> createState() => _EcranConnexionState();
}

class _EcranConnexionState extends ConsumerState<EcranConnexion> {
  final _pseudoController = TextEditingController();
  String? _routeEnCours;

  @override
  void initState() {
    super.initState();
    // Lance la musique du menu une fois l'écran affiché.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(audioServiceProvider).demarrerMenu();
      }
    });
    _chargerDonneesInitiales();
  }

  @override
  void dispose() {
    _pseudoController.dispose();
    super.dispose();
  }

  /// Pré-remplit le dernier pseudo utilisé et vérifie s'il y a une partie à reprendre.
  Future<void> _chargerDonneesInitiales() async {
    _pseudoController.text = await leaderboardService.chargerPseudo();
    final route = await leaderboardService.chargerRouteEnCours();
    if (mounted) {
      setState(() => _routeEnCours = route);
    }
  }

  /// Valide le pseudo, démarre une nouvelle partie au Chapitre 1 et lance l'audio.
  Future<void> _rejoindreJeu(String role) async {
    final pseudo = _pseudoController.text.trim();
    if (pseudo.length < 2 || pseudo.length > 20) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Choisissez un pseudo de 2 à 20 caractères.'),
        ),
      );
      return;
    }

    await leaderboardService.enregistrerPseudo(pseudo);
    await leaderboardService.demarrerPartie();
    ref.read(scenarioDemarrageProvider.notifier).reinitialiser();
    final route = role == 'passe' ? '/passe' : '/futur';
    await leaderboardService.enregistrerRouteEnCours(route);
    ref.read(audioServiceProvider).demarrerAmbiance(
      bruitFond: role == 'passe' ? BruitFond.passe : BruitFond.futur,
    );
    if (!mounted) return;
    context.go(route);
  }

  /// Relance une partie sauvegardée exactement à l'écran où le joueur s'était arrêté.
  void _reprendrePartie() {
    final route = _routeEnCours;
    if (route == null) return;
    final bruitFond = route.contains('passe')
        ? BruitFond.passe
        : route.contains('futur')
        ? BruitFond.futur
        : null;
    ref.read(audioServiceProvider).demarrerAmbiance(bruitFond: bruitFond);
    context.go(route);
  }

  /// Supprime la partie en cours si le joueur ne souhaite plus la reprendre.
  Future<void> _abandonnerPartie() async {
    await leaderboardService.effacerRouteEnCours();
    if (mounted) {
      setState(() => _routeEnCours = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Illustration de fond du menu (Passé à gauche, Futur à droite).
          Image.asset(
            'assets/images/menu_principal.jpeg',
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
          ),
          // Voile sombre progressif pour que le texte reste bien lisible dessus.
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.42),
                  Colors.black.withValues(alpha: 0.68),
                  Colors.black.withValues(alpha: 0.88),
                ],
                stops: const [0.0, 0.42, 1.0],
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 24,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const EnteteMenuPrincipal(),
                      const SizedBox(height: 24),
                      PanneauMenu(
                        child: TextField(
                          controller: _pseudoController,
                          maxLength: 20,
                          textCapitalization: TextCapitalization.words,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.0,
                          ),
                          decoration: decorationChampMenu(
                            label: 'PSEUDONYME',
                            hint: '2 à 20 caractères',
                            icone: Icons.badge_outlined,
                          ),
                        ),
                      ),
                      if (_routeEnCours != null) ...[
                        const SizedBox(height: 16),
                        BanniereReprisePartie(
                          routeEnCours: _routeEnCours!,
                          onReprendre: _reprendrePartie,
                          onAbandonner: _abandonnerPartie,
                        ),
                      ],
                      const SizedBox(height: 18),
                      SectionSelectionRole(onChoisirRole: _rejoindreJeu),
                      const SizedBox(height: 16),
                      const PanneauClassement(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
