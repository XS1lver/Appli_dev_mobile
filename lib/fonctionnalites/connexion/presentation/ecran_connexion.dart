import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class EcranConnexion extends StatelessWidget {
  const EcranConnexion({super.key});

  void _rejoindreJeu(BuildContext context, String role) {
    // Navigation directe vers l'interface correspondante
    if (role == 'passe') {
      context.go('/passe');
    } else {
      context.go('/futur');
    }
  }

  void _rejoindreChapitre2(BuildContext context, String role) {
    context.go(role == 'passe' ? '/chapitre2/passe' : '/chapitre2/futur');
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
              const SizedBox(
                height: 64,
              ), // Espace agrandi suite au retrait du champ texte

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
                    auClic: () => _rejoindreJeu(context, 'passe'),
                  ),
                  _BoutonRole(
                    titre: 'LE FUTUR',
                    sousTitre: 'Le Stratège',
                    icone: Icons.memory,
                    couleur: Colors.blue.shade700,
                    auClic: () => _rejoindreJeu(context, 'futur'),
                  ),
                ],
              ),
              const SizedBox(height: 44),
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
                    auClic: () => _rejoindreChapitre2(context, 'passe'),
                  ),
                  _BoutonRole(
                    titre: 'LE FUTUR',
                    sousTitre: 'Exécutant des objets',
                    icone: Icons.memory,
                    couleur: Colors.teal.shade400,
                    auClic: () => _rejoindreChapitre2(context, 'futur'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Widget privé réutilisable pour les cartes de sélection de rôle
class _BoutonRole extends StatelessWidget {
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
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: auClic,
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
