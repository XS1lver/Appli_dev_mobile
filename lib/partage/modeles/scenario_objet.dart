class ConceptObjet {
  final String code;
  final String titre;
  final String theorie;
  final String objet;
  final String consigne;
  final List<String> choix;
  final String solution;

  const ConceptObjet({
    required this.code,
    required this.titre,
    required this.theorie,
    required this.objet,
    required this.consigne,
    required this.choix,
    required this.solution,
  });
}

const conceptsObjet = [
  ConceptObjet(
    code: 'OBJ-101',
    titre: 'Classe et objet',
    theorie: 'Une classe décrit un modèle. Un objet est une instance concrète de ce modèle, avec son propre état.',
    objet: 'CapteurNord',
    consigne: 'Choisissez ce qui crée un objet à partir de la classe Capteur.',
    choix: [
      'CapteurNord = Capteur()',
      'class CapteurNord',
      'Capteur -> CapteurNord',
    ],
    solution: 'CapteurNord = Capteur()',
  ),
  ConceptObjet(
    code: 'OBJ-204',
    titre: 'Encapsulation',
    theorie: 'L’encapsulation protège l’état interne d’un objet et impose un accès contrôlé à ses données.',
    objet: 'CapteurNord',
    consigne: 'Quelle propriété garde la température privée et contrôlée ?',
    choix: ['_temperature', 'temperature publique', 'temperature globale'],
    solution: '_temperature',
  ),
  ConceptObjet(
    code: 'OBJ-318',
    titre: 'Héritage',
    theorie: 'L’héritage permet à une classe spécialisée de réutiliser et compléter le comportement d’une classe de base.',
    objet: 'CapteurThermique',
    consigne: 'Quelle relation réutilise le comportement général de Module ?',
    choix: [
      'CapteurThermique extends Module',
      'Module extends CapteurThermique',
      'CapteurThermique copies Module',
    ],
    solution: 'CapteurThermique extends Module',
  ),
  ConceptObjet(
    code: 'OBJ-427',
    titre: 'Polymorphisme',
    theorie: 'Le polymorphisme permet d’appeler la même opération sur plusieurs objets, chacun fournissant son comportement.',
    objet: 'Module actif',
    consigne: 'Quelle opération commune peut avoir un comportement propre à chaque module ?',
    choix: ['activer()', 'renommerClasse()', 'dupliquerSource()'],
    solution: 'activer()',
  ),
  ConceptObjet(
    code: 'OBJ-530',
    titre: 'Abstraction',
    theorie: 'Une abstraction expose un contrat essentiel et masque les détails de réalisation.',
    objet: 'Interface réseau',
    consigne: 'Quel contrat définit uniquement les opérations attendues ?',
    choix: [
      'Interface Connectable',
      'Copie du code réseau',
      'Variable de connexion globale',
    ],
    solution: 'Interface Connectable',
  ),
];
