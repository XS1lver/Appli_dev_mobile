import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../chapitre1/modeles/scenario_demarrage.dart';
import '../../../partage/modeles/score_leaderboard.dart';
import '../../../partage/services/audio_service.dart';
import '../../../partage/services/leaderboard_service.dart';

class EcranConnexion extends ConsumerStatefulWidget {
  const EcranConnexion({super.key});

  @override
  ConsumerState<EcranConnexion> createState() => _EcranConnexionState();
}

class _EcranConnexionState extends ConsumerState<EcranConnexion> {
  final _pseudoController = TextEditingController();
  final _rechercheController = TextEditingController();
  List<ScoreLeaderboard> _scores = [];
  ScoreLeaderboard? _joueurRecherche;
  String? _routeEnCours;
  bool _chargementClassement = true;
  bool _rechercheEffectuee = false;
  bool _chargementRecherche = false;
  String? _erreurClassement;

  @override
  void initState() {
    super.initState();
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
    _rechercheController.dispose();
    super.dispose();
  }

  Future<void> _chargerDonneesInitiales() async {
    _pseudoController.text = await leaderboardService.chargerPseudo();
    final route = await leaderboardService.chargerRouteEnCours();
    if (mounted) {
      setState(() => _routeEnCours = route);
    }
    await _chargerClassement();
  }

  Future<void> _chargerClassement() async {
    setState(() {
      _chargementClassement = true;
      _erreurClassement = null;
    });
    try {
      final scores = await leaderboardService.chargerClassement();
      if (mounted) setState(() => _scores = scores);
    } catch (_) {
      if (mounted) {
        setState(
          () => _erreurClassement = 'Serveur de classement indisponible',
        );
      }
    } finally {
      if (mounted) setState(() => _chargementClassement = false);
    }
  }

  Future<void> _rechercherJoueur() async {
    final pseudo = _rechercheController.text.trim();
    if (pseudo.isEmpty) return;
    setState(() {
      _chargementRecherche = true;
      _rechercheEffectuee = true;
    });
    try {
      final joueur = await leaderboardService.rechercherJoueur(pseudo);
      if (mounted) setState(() => _joueurRecherche = joueur);
    } catch (_) {
      if (mounted) {
        setState(() {
          _joueurRecherche = null;
          _erreurClassement = 'Recherche impossible: serveur indisponible';
        });
      }
    } finally {
      if (mounted) setState(() => _chargementRecherche = false);
    }
  }

  Future<void> _rejoindreJeu(String role, {bool chapitre2 = false}) async {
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
    final route = chapitre2
        ? (role == 'passe' ? '/chapitre2/passe' : '/chapitre2/futur')
        : (role == 'passe' ? '/passe' : '/futur');
    await leaderboardService.enregistrerRouteEnCours(route);
    ref.read(audioServiceProvider).demarrerAmbiance(
          bruitFond: role == 'passe' ? BruitFond.passe : BruitFond.futur,
        );
    if (!mounted) return;
    context.go(route);
  }

  BruitFond? _bruitFondPourRoute(String route) {
    if (route.contains('passe')) return BruitFond.passe;
    if (route.contains('futur')) return BruitFond.futur;
    return null;
  }

  String _libelleRoute(String route) {
    return switch (route) {
      '/passe' => 'Chapitre 1 — Le Passé',
      '/futur' => 'Chapitre 1 — Le Futur',
      '/chapitre2/passe' => 'Chapitre 2 — Le Passé',
      '/chapitre2/futur' => 'Chapitre 2 — Le Futur',
      _ => 'Partie sauvegardée',
    };
  }

  Future<void> _abandonnerPartie() async {
    await leaderboardService.effacerRouteEnCours();
    if (mounted) {
      setState(() => _routeEnCours = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'PROTOCOLE D\'INITIALISATION',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2.0,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: 360,
                child: TextField(
                  controller: _pseudoController,
                  maxLength: 20,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'PSEUDONYME',
                    hintText: '2 à 20 caractères',
                    prefixIcon: Icon(Icons.person_outline),
                    border: OutlineInputBorder(),
                    counterText: '',
                  ),
                ),
              ),
              const SizedBox(height: 32),
              if (_routeEnCours != null) ...[
                SizedBox(
                  width: 420,
                  child: Card(
                    color: Colors.teal.withValues(alpha: 0.14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(color: Colors.tealAccent.withValues(alpha: 0.6)),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.play_circle_outline,
                            color: Colors.tealAccent,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'PARTIE EN COURS',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.tealAccent,
                                    fontSize: 12,
                                  ),
                                ),
                                Text(
                                  _libelleRoute(_routeEnCours!),
                                  style: const TextStyle(fontSize: 13),
                                ),
                              ],
                            ),
                          ),
                          FilledButton(
                            onPressed: () {
                              final audio = ref.read(audioServiceProvider);
                              audio.jouerBouton();
                              audio.demarrerAmbiance(
                                bruitFond: _bruitFondPourRoute(_routeEnCours!),
                              );
                              context.go(_routeEnCours!);
                            },
                            child: const Text('REPRENDRE'),
                          ),
                          IconButton(
                            tooltip: 'Abandonner la partie en cours',
                            onPressed: () {
                              ref.read(audioServiceProvider).jouerBouton();
                              _abandonnerPartie();
                            },
                            icon: const Icon(Icons.close, size: 18),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],

              const Text(
                'SÉLECTIONNEZ VOTRE VECTEUR TEMPOREL :',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
              const SizedBox(height: 24),

              // Boutons de sélection de rôle
              Wrap(
                spacing: 24,
                runSpacing: 24,
                alignment: WrapAlignment.center,
                children: [
                  _BoutonRole(
                    titre: 'LE PASSÉ',
                    sousTitre: 'L\'Exécutant',
                    icone: Icons.build,
                    couleur: Colors.orange.shade700,
                    auClic: () => _rejoindreJeu('passe'),
                  ),
                  _BoutonRole(
                    titre: 'LE FUTUR',
                    sousTitre: 'Le Stratège',
                    icone: Icons.memory,
                    couleur: Colors.blue.shade700,
                    auClic: () => _rejoindreJeu('futur'),
                  ),
                ],
              ),
              const SizedBox(height: 36),
              const Divider(color: Colors.white24),
              const SizedBox(height: 20),
              const Text(
                'CHAPITRE 2  /  L’AVÈNEMENT DE L’OBJET',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white70,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 20),
              Wrap(
                spacing: 16,
                runSpacing: 16,
                alignment: WrapAlignment.center,
                children: [
                  _BoutonRole(
                    titre: 'LE PASSÉ',
                    sousTitre: 'Stratège des tiroirs',
                    icone: Icons.lock_open,
                    couleur: Colors.orange.shade700,
                    auClic: () => _rejoindreJeu('passe', chapitre2: true),
                  ),
                  _BoutonRole(
                    titre: 'LE FUTUR',
                    sousTitre: 'Exécutant des objets',
                    icone: Icons.memory,
                    couleur: Colors.teal.shade400,
                    auClic: () => _rejoindreJeu('futur', chapitre2: true),
                  ),
                ],
              ),
              const SizedBox(height: 36),
              const Divider(color: Colors.white24),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'MEILLEURS TEMPS',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    tooltip: 'Actualiser le classement',
                    onPressed: () {
                      ref.read(audioServiceProvider).jouerBouton();
                      _chargerClassement();
                    },
                    icon: const Icon(Icons.refresh),
                  ),
                ],
              ),
              if (_erreurClassement != null)
                Text(
                  _erreurClassement!,
                  style: const TextStyle(color: Colors.redAccent),
                ),
              if (_chargementClassement)
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: CircularProgressIndicator(),
                )
              else if (_scores.isEmpty && _erreurClassement == null)
                const Padding(
                  padding: EdgeInsets.all(12),
                  child: Text('Aucun temps enregistré.'),
                )
              else
                SizedBox(
                  width: 420,
                  child: Column(
                    children: [
                      for (var index = 0; index < _scores.length; index++)
                        _LigneScore(score: _scores[index], rang: index + 1),
                    ],
                  ),
                ),
              const SizedBox(height: 20),
              SizedBox(
                width: 420,
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _rechercheController,
                        textInputAction: TextInputAction.search,
                        onSubmitted: (_) => _rechercherJoueur(),
                        decoration: const InputDecoration(
                          labelText: 'Rechercher un joueur',
                          prefixIcon: Icon(Icons.search),
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filled(
                      tooltip: 'Rechercher',
                      onPressed: _chargementRecherche
                          ? null
                          : () {
                              ref.read(audioServiceProvider).jouerBouton();
                              _rechercherJoueur();
                            },
                      icon: const Icon(Icons.arrow_forward),
                    ),
                  ],
                ),
              ),
              if (_chargementRecherche)
                const Padding(
                  padding: EdgeInsets.all(12),
                  child: CircularProgressIndicator(),
                )
              else if (_rechercheEffectuee)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: _joueurRecherche == null
                      ? const Text('Aucun temps trouvé pour ce pseudo.')
                      : SizedBox(
                          width: 420,
                          child: _LigneScore(
                            score: _joueurRecherche!,
                            rang: _joueurRecherche!.rang,
                            joueurRecherche: true,
                          ),
                        ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LigneScore extends StatelessWidget {
  const _LigneScore({
    required this.score,
    required this.rang,
    this.joueurRecherche = false,
  });

  final ScoreLeaderboard score;
  final int? rang;
  final bool joueurRecherche;

  @override
  Widget build(BuildContext context) {
    final totalSecondes = score.tempsMs ~/ 1000;
    final centiemes = (score.tempsMs % 1000) ~/ 10;
    final temps =
        '${(totalSecondes ~/ 60).toString().padLeft(2, '0')}:'
        '${(totalSecondes % 60).toString().padLeft(2, '0')}.'
        '${centiemes.toString().padLeft(2, '0')}';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: joueurRecherche
            ? Colors.teal.withValues(alpha: 0.18)
            : Colors.white.withValues(alpha: 0.04),
        border: Border(
          bottom: BorderSide(color: Colors.white.withValues(alpha: 0.12)),
        ),
      ),
      child: Row(
        children: [
          SizedBox(width: 42, child: Text(rang == null ? '-' : '#$rang')),
          Expanded(
            child: Text(
              score.pseudo,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Text(temps, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

/// Widget privé réutilisable pour les cartes de sélection de rôle
class _BoutonRole extends ConsumerWidget {
  final String titre;
  final String sousTitre;
  final IconData icone;
  final Color couleur;
  final VoidCallback auClic;

  const _BoutonRole({
    required this.titre,
    required this.sousTitre,
    required this.icone,
    required this.couleur,
    required this.auClic,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          ref.read(audioServiceProvider).jouerBouton();
          auClic();
        },
        borderRadius: BorderRadius.circular(16),
        hoverColor: couleur.withValues(alpha: 0.1),
        child: Container(
          width: 160,
          padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
          decoration: BoxDecoration(
            border: Border.all(color: couleur, width: 2),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              Icon(icone, size: 56, color: couleur),
              const SizedBox(height: 16),
              Text(
                titre,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: couleur,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                sousTitre,
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
