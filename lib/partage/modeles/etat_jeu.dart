// partage/modeles/etat_jeu.dart

enum RoleJoueur { passe, futur }
enum PhaseJeu { chapitre1, transition, chapitre2 }

class EtatJeu {
  final String idSession;
  final PhaseJeu phaseActuelle;
  
  // Variables du Chapitre 1 (Impératif)
  final Map<String, bool> interrupteursServeur; // Manipulés par le Passé
  final int nombreErreursSequence;              // Affiché au Futur
  final bool systemePlante;                     // Déclenche la bascule
  
  // Variables du Chapitre 2 (Objet)
  final List<String> conceptsDebloques;         // Trouvés par le Passé
  final Map<String, dynamic> proprietesObjets;  // Configurées par le Futur

  EtatJeu({
    required this.idSession,
    required this.phaseActuelle,
    required this.interrupteursServeur,
    required this.nombreErreursSequence,
    required this.systemePlante,
    required this.conceptsDebloques,
    required this.proprietesObjets,
  });

  // Méthodes de_json / vers_json pour la sérialisation réseau
}