class ScenarioChapitre1 {
  final List<String> pagesManuel;
  final List<List<String>> combinaisonsPages;
  final int nombreBoutons;
  final List<int> boutonsAActiver;
  final List<String> codesEtapes;
  final List<String> messagesEtapes;
  final List<String> codesDeverrouillage;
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
