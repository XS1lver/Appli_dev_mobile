import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../noyau/theme/couleurs_epoques.dart';
import '../../../../partage/services/audio_service.dart';
import 'panneau_menu.dart';

/// Carte affichée lorsqu'une partie sauvegardée peut être reprise.
class BanniereReprisePartie extends ConsumerWidget {
  final String routeEnCours;
  final VoidCallback onReprendre;
  final VoidCallback onAbandonner;

  const BanniereReprisePartie({
    super.key,
    required this.routeEnCours,
    required this.onReprendre,
    required this.onAbandonner,
  });

  /// Transforme la route technique (`/chapitre2/passe`) en texte lisible.
  String _libelleRoute(String route) {
    return switch (route) {
      '/passe' => 'Chapitre 1 — Le Passé',
      '/futur' => 'Chapitre 1 — Le Futur',
      '/chapitre2/passe' => 'Chapitre 2 — Le Passé',
      '/chapitre2/futur' => 'Chapitre 2 — Le Futur',
      _ => 'Partie sauvegardée',
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return PanneauMenu(
      bordure: cyanMachine.withValues(alpha: 0.65),
      couleurFond: const Color(0xD8051A20),
      child: Row(
        children: [
          const Icon(Icons.play_circle_outline, color: cyanMachine),
          const SizedBox(width: 12),
          // Nom du chapitre et de l'époque où le joueur s'était arrêté.
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'PARTIE EN COURS',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: cyanMachine,
                    fontSize: 11,
                    letterSpacing: 1.1,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _libelleRoute(routeEnCours),
                  style: const TextStyle(fontSize: 13, color: Colors.white),
                ),
              ],
            ),
          ),
          // Bouton principal pour retourner directement dans la partie.
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: cyanMachine,
              foregroundColor: Colors.black,
              textStyle: const TextStyle(
                fontWeight: FontWeight.bold,
                letterSpacing: 0.8,
              ),
            ),
            onPressed: () {
              ref.read(audioServiceProvider).jouerBouton();
              onReprendre();
            },
            child: const Text('REPRENDRE'),
          ),
          // Petite croix pour supprimer la sauvegarde en cours.
          IconButton(
            tooltip: 'Abandonner la partie en cours',
            color: Colors.white70,
            onPressed: () {
              ref.read(audioServiceProvider).jouerBouton();
              onAbandonner();
            },
            icon: const Icon(Icons.close, size: 18),
          ),
        ],
      ),
    );
  }
}
