enum RoleJoueur { passe, futur }

enum PhaseJeu { chapitre1, transition, chapitre2 }

class RapportProgression {
  final String idSession;
  final RoleJoueur role;
  final PhaseJeu phase;
  final int nombreErreurs;
  final List<String> conceptsValides;
  final DateTime horodatage;

  const RapportProgression({
    required this.idSession,
    required this.role,
    required this.phase,
    required this.nombreErreurs,
    required this.conceptsValides,
    required this.horodatage,
  });

  Map<String, dynamic> toJson() => {
        'session_id': idSession,
        'role': role.name,
        'phase': phase.name,
        'errors_count': nombreErreurs,
        'concepts_unlocked': conceptsValides,
        'completed_at': horodatage.toIso8601String(),
      };
}