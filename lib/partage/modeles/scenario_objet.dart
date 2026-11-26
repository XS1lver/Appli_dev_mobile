class ConceptObjet {
  final String id;
  final String code;
  final String titre;
  final String theorie;
  final String objet;
  final String consigne;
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
