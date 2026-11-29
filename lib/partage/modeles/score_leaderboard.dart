/// Représente une ligne du classement reçue depuis le serveur.
class ScoreLeaderboard {
  /// Nom affiché du joueur.
  final String pseudo;

  /// Temps total réalisé sur la partie, en millisecondes.
  final int tempsMs;

  /// Position du joueur dans le classement (1 = premier), optionnelle.
  final int? rang;

  const ScoreLeaderboard({
    required this.pseudo,
    required this.tempsMs,
    this.rang,
  });

  /// Construit un [ScoreLeaderboard] à partir du JSON renvoyé par l'API.
  factory ScoreLeaderboard.fromJson(Map<String, dynamic> json) {
    return ScoreLeaderboard(
      pseudo: json['pseudo'] as String,
      tempsMs: json['elapsedMs'] as int,
      rang: json['rank'] as int?,
    );
  }
}
