/// Modèle qui regroupe toutes les données du Chapitre 1 reçues du serveur :
/// - côté Futur : les textes du manuel et les combinaisons attendues,
/// - côté Passé : les boutons à activer, les codes d'erreur et les clés à dicter.
class ScenarioChapitre1 {
  /// Texte affiché sur chaque page du manuel dans le Futur.
  final List<String> pagesManuel;

  /// Suite de flèches attendue pour déverrouiller chaque page (sauf la page 1).
  final List<List<String>> combinaisonsPages;

  /// Nombre total de boutons présents sur le panneau de contrôle du Passé.
  final int nombreBoutons;

  /// Liste ordonnée des index de boutons à activer pour démarrer la machine.
  final List<int> boutonsAActiver;

  /// Codes affichés sur l'écran de diagnostic après chaque étape réussie.
  final List<String> codesEtapes;

  /// Messages explicatifs affichés après chaque étape réussie.
  final List<String> messagesEtapes;

  /// Clés de déverrouillage (ex: flèches) à dicter oralement au joueur du Futur.
  final List<String> codesDeverrouillage;

  /// Indique quelle clé de [codesDeverrouillage] afficher selon l'étape en cours.
  final List<int> codeDeverrouillageParEtape;

  final String codeInitial;
  final String messageInitial;
  final String codeErreur;
  final String messageErreur;
  final String messageTermine;

  const ScenarioChapitre1({
    required this.pagesManuel,
    required this.combinaisonsPages,
    required this.nombreBoutons,
    required this.boutonsAActiver,
    required this.codesEtapes,
    required this.messagesEtapes,
    required this.codesDeverrouillage,
    required this.codeDeverrouillageParEtape,
    required this.codeInitial,
    required this.messageInitial,
    required this.codeErreur,
    required this.messageErreur,
    required this.messageTermine,
  });

  /// Construit l'objet Dart à partir du JSON renvoyé par l'API `/chapitre1`.
  factory ScenarioChapitre1.fromJson(Map<String, dynamic> json) {
    final manuel = json['manuel'] as Map<String, dynamic>;
    final demarrage = json['demarrage'] as Map<String, dynamic>;
    return ScenarioChapitre1(
      pagesManuel: (manuel['pages'] as List<dynamic>).cast<String>(),
      combinaisonsPages: (manuel['combinaisons'] as List<dynamic>)
          .map((combinaison) => (combinaison as List<dynamic>).cast<String>())
          .toList(),
      nombreBoutons: demarrage['nombreBoutons'] as int,
      boutonsAActiver: (demarrage['boutonsAActiver'] as List<dynamic>)
          .cast<int>(),
      codesEtapes: (demarrage['codesEtapes'] as List<dynamic>).cast<String>(),
      messagesEtapes: (demarrage['messagesEtapes'] as List<dynamic>)
          .cast<String>(),
      codesDeverrouillage: (demarrage['codesDeverrouillage'] as List<dynamic>)
          .cast<String>(),
      codeDeverrouillageParEtape:
          (demarrage['codeDeverrouillageParEtape'] as List<dynamic>)
              .cast<int>(),
      codeInitial: demarrage['codeInitial'] as String,
      messageInitial: demarrage['messageInitial'] as String,
      codeErreur: demarrage['codeErreur'] as String,
      messageErreur: demarrage['messageErreur'] as String,
      messageTermine: demarrage['messageTermine'] as String,
    );
  }
}
