/// Représente une étape (un tiroir / une boîte) du Chapitre 2 reçue du serveur.
///
/// Chaque étape associe :
/// - côté Futur : un [code] à dicter, le nom de l'[objet], la [consigne] et les [choix] possibles ;
/// - côté Passé : le [titre] et le texte de [theorie] à lire au joueur du Futur.
class ConceptObjet {
  /// Identifiant unique de la question côté serveur.
  final String id;

  /// Code à 7 caractères (ex: OBJ-101) dicté par le Futur au Passé.
  final String code;

  /// Nom du concept de programmation orientée objet (côté Passé).
  final String titre;

  /// Explication théorique lue oralement par le joueur du Passé.
  final String theorie;

  /// Nom du module / objet à configurer (côté Futur).
  final String objet;

  /// Question ou consigne affichée au joueur du Futur.
  final String consigne;

  /// Liste des réponses proposées au joueur du Futur.
  final List<String> choix;

  const ConceptObjet({
    required this.id,
    required this.code,
    required this.titre,
    required this.theorie,
    required this.objet,
    required this.consigne,
    required this.choix,
  });

  /// Transforme les données JSON renvoyées par le serveur en objet [ConceptObjet].
  factory ConceptObjet.fromJson(Map<String, dynamic> json) {
    return ConceptObjet(
      id: json['id'] as String,
      code: json['code'] as String,
      titre: json['titre'] as String,
      theorie: json['theorie'] as String,
      objet: json['objet'] as String,
      consigne: json['consigne'] as String,
      choix: (json['choix'] as List<dynamic>).cast<String>(),
    );
  }
}
