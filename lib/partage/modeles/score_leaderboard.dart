class ScoreLeaderboard {
  final String pseudo;
  final int tempsMs;
  final int? rang;

  const ScoreLeaderboard({
    required this.pseudo,
    required this.tempsMs,
    this.rang,
  });

  factory ScoreLeaderboard.fromJson(Map<String, dynamic> json) {
    return ScoreLeaderboard(
      pseudo: json['pseudo'] as String,
      tempsMs: json['elapsedMs'] as int,
      rang: json['rank'] as int?,
    );
  }
}
