import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../noyau/theme/couleurs_epoques.dart';
import '../../../../partage/services/audio_service.dart';
import 'panneau_menu.dart';

/// Panneau de sélection de l'époque (Passé ou Futur) pour démarrer la partie.
class SectionSelectionRole extends StatelessWidget {
  final ValueChanged<String> onChoisirRole;

  const SectionSelectionRole({super.key, required this.onChoisirRole});

  @override
  Widget build(BuildContext context) {
    return PanneauMenu(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.22),
                  ),
                ),
                child: const Text(
                  'NOUVELLE PARTIE',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'VECTEUR TEMPOREL',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.1,
                    color: Colors.white70,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'Sélectionnez votre époque pour démarrer',
            style: TextStyle(fontSize: 12, color: Colors.white54),
          ),
          const SizedBox(height: 14),
          // Deux cartes côte à côte : Le Passé à gauche (orange) et Le Futur à droite (cyan).
          Row(
            children: [
              Expanded(
                child: BoutonRole(
                  titre: 'LE PASSÉ',
                  sousTitre: 'L\'Exécutant',
                  icone: Icons.build,
                  couleur: orangeMachine,
                  auClic: () => onChoisirRole('passe'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: BoutonRole(
                  titre: 'LE FUTUR',
                  sousTitre: 'Le Stratège',
                  icone: Icons.memory,
                  couleur: cyanMachine,
                  auClic: () => onChoisirRole('futur'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Carte interactive représentant un rôle temporel (Passé ou Futur).
class BoutonRole extends ConsumerWidget {
  final String titre;
  final String sousTitre;
  final IconData icone;
  final Color couleur;
  final VoidCallback auClic;

  const BoutonRole({
    super.key,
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
        borderRadius: BorderRadius.circular(12),
        hoverColor: couleur.withValues(alpha: 0.14),
        splashColor: couleur.withValues(alpha: 0.24),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 12),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                couleur.withValues(alpha: 0.18),
                const Color(0xE0060A0F),
              ],
            ),
            border: Border.all(
              color: couleur.withValues(alpha: 0.78),
              width: 1.5,
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Icône du rôle dans un petit cercle coloré.
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: couleur.withValues(alpha: 0.14),
                  border: Border.all(color: couleur.withValues(alpha: 0.4)),
                ),
                child: Icon(icone, size: 32, color: couleur),
              ),
              const SizedBox(height: 12),
              // FittedBox rétrécit le titre si l'écran du téléphone est très étroit.
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  titre,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                    color: couleur,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                sousTitre,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.white70,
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
