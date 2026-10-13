import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../partage/modeles/gestionnaire_session.dart';

class EcranConnexion extends ConsumerStatefulWidget {
  const EcranConnexion({super.key});

  @override
  ConsumerState<EcranConnexion> createState() => _EcranConnexionState();
}
class _EcranConnexionState extends ConsumerState<EcranConnexion> {
  final _controleurCodeSession = TextEditingController();

  @override
  void dispose() {
    _controleurCodeSession.dispose();
    super.dispose();
  }

  void _rejoindreJeu(String role) {
    final codeSession = _controleurCodeSession.text.trim();
    
    if (codeSession.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez entrer un code de session partagé')),
      );
      return;
    }
    
    // 3. Sauvegarder dans Riverpod (ref est disponible dans un ConsumerState)
    ref.read(fournisseurSession.notifier).rejoindreSession(codeSession, role);

    // 4. Naviguer vers la bonne page avec GoRouter
    if (role == 'passe') {
      context.go('/passe');
    } else {
      context.go('/futur');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView( // Prévient les erreurs de dépassement avec le clavier
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'PROTOCOLE DE SYNCHRONISATION',
                style: TextStyle(
                  fontSize: 28, 
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2.0,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 48),
              
              // Champ de saisie pour la session
              SizedBox(
                width: 320,
                child: TextField(
                  controller: _controleurCodeSession,
                  textAlign: TextAlign.center,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    labelText: 'Code de la session',
                    prefixIcon: Icon(Icons.hub),
                  ),
                ),
              ),
              const SizedBox(height: 48),
              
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
        hoverColor: couleur.withOpacity(0.1),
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