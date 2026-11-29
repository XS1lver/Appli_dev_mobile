import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../noyau/theme/couleurs_epoques.dart';
import '../../../../partage/modeles/score_leaderboard.dart';
import '../../../../partage/services/audio_service.dart';
import '../../../../partage/services/leaderboard_service.dart';
import 'panneau_menu.dart';

/// Panneau autonome affichant le classement des meilleurs temps et la recherche.
class PanneauClassement extends ConsumerStatefulWidget {
  const PanneauClassement({super.key});

  @override
  ConsumerState<PanneauClassement> createState() => _PanneauClassementState();
}

class _PanneauClassementState extends ConsumerState<PanneauClassement> {
  final _rechercheController = TextEditingController();
  List<ScoreLeaderboard> _scores = [];
  ScoreLeaderboard? _joueurRecherche;
  bool _chargementClassement = true;
  bool _rechercheEffectuee = false;
  bool _chargementRecherche = false;
  String? _erreurClassement;

  @override
  void initState() {
    super.initState();
    // Charge le classement automatiquement dès l'ouverture du menu.
    _chargerClassement();
  }

  @override
  void dispose() {
    _rechercheController.dispose();
    super.dispose();
  }

  /// Demande au serveur les 10 meilleurs temps enregistrés.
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

  /// Interroge le serveur pour retrouver le score et le rang du pseudo tapé.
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

  @override
  Widget build(BuildContext context) {
    return PanneauMenu(
      child: Column(
        children: [
          Row(
            children: [
              const Icon(
                Icons.emoji_events_outlined,
                color: orangeMachine,
                size: 18,
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'MEILLEURS TEMPS',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.3,
                    color: Colors.white,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Actualiser le classement',
                color: cyanMachine,
                onPressed: () {
                  ref.read(audioServiceProvider).jouerBouton();
                  _chargerClassement();
                },
                icon: const Icon(Icons.refresh, size: 20),
              ),
            ],
          ),
          if (_erreurClassement != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                _erreurClassement!,
                style: const TextStyle(color: Colors.redAccent, fontSize: 12),
                textAlign: TextAlign.center,
              ),
            ),
          if (_chargementClassement)
            const Padding(
              padding: EdgeInsets.all(16),
              child: CircularProgressIndicator(color: cyanMachine),
            )
          else if (_scores.isEmpty && _erreurClassement == null)
            const Padding(
              padding: EdgeInsets.all(12),
              child: Text(
                'Aucun temps enregistré.',
                style: TextStyle(color: Colors.white70),
              ),
            )
          else
            Column(
              children: [
                for (var index = 0; index < _scores.length; index++)
                  _LigneScore(score: _scores[index], rang: index + 1),
              ],
            ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _rechercheController,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => _rechercherJoueur(),
                  style: const TextStyle(color: Colors.white),
                  decoration: decorationChampMenu(
                    label: 'Rechercher un joueur',
                    icone: Icons.search,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                tooltip: 'Rechercher',
                style: IconButton.styleFrom(
                  backgroundColor: cyanMachine,
                  foregroundColor: Colors.black,
                ),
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
          if (_chargementRecherche)
            const Padding(
              padding: EdgeInsets.all(12),
              child: CircularProgressIndicator(color: cyanMachine),
            )
          else if (_rechercheEffectuee)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: _joueurRecherche == null
                  ? const Text(
                      'Aucun temps trouvé pour ce pseudo.',
                      style: TextStyle(color: Colors.white70),
                    )
                  : _LigneScore(
                      score: _joueurRecherche!,
                      rang: _joueurRecherche!.rang,
                      joueurRecherche: true,
                    ),
            ),
        ],
      ),
    );
  }
}

/// Affiche une ligne du tableau des scores (rang, pseudo et temps formaté `MM:SS.CC`).
class _LigneScore extends StatelessWidget {
  const _LigneScore({
    required this.score,
    required this.rang,
    this.joueurRecherche = false,
  });

  final ScoreLeaderboard score;
  final int? rang;
  final bool joueurRecherche;

  /// Donne une couleur spéciale au podium (#1 orange, #2 et #3 cyan).
  Color _couleurRang() {
    if (rang == 1) return orangeMachine;
    if (rang == 2 || rang == 3) return cyanMachine;
    return Colors.white70;
  }

  @override
  Widget build(BuildContext context) {
    // Convertit les millisecondes en minutes, secondes et centièmes.
    final totalSecondes = score.tempsMs ~/ 1000;
    final centiemes = (score.tempsMs % 1000) ~/ 10;
    final temps =
        '${(totalSecondes ~/ 60).toString().padLeft(2, '0')}:'
        '${(totalSecondes % 60).toString().padLeft(2, '0')}.'
        '${centiemes.toString().padLeft(2, '0')}';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: joueurRecherche
            ? cyanMachine.withValues(alpha: 0.14)
            : Colors.white.withValues(alpha: 0.04),
        border: Border(
          bottom: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 42,
            child: Text(
              rang == null ? '-' : '#$rang',
              style: TextStyle(
                color: _couleurRang(),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Expanded(
            child: Text(
              score.pseudo,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white),
            ),
          ),
          Text(
            temps,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
