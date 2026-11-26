enum RoleJoueur { passe, futur }

enum PhaseJeu { chapitre1, transition, chapitre2 }

class ProgressionChapitre1 {
  final int etape;
  final int nombreErreurs;
  final List<bool> boutonsActifs;
  final List<bool> pagesDeverrouillees;
  final int pageCourante;

  const ProgressionChapitre1({
    required this.etape,
    required this.nombreErreurs,
    required this.boutonsActifs,
    required this.pagesDeverrouillees,
    required this.pageCourante,
  });

  factory ProgressionChapitre1.initial() => const ProgressionChapitre1(
        etape: 0,
        nombreErreurs: 0,
        boutonsActifs: [],
        pagesDeverrouillees: [true, false, false, false, false],
        pageCourante: 0,
      );

  Map<String, dynamic> toJson() => {
        'etape': etape,
        'nombre_erreurs': nombreErreurs,
        'boutons_actifs': boutonsActifs,
        'pages_deverrouillees': pagesDeverrouillees,
        'page_courante': pageCourante,
      };

  factory ProgressionChapitre1.fromJson(Map<String, dynamic>? json) {
    if (json == null) return ProgressionChapitre1.initial();

    final rawBoutons = json['boutons_actifs'];
    final boutons = rawBoutons is List
        ? rawBoutons.map((e) => e == true).toList()
        : <bool>[];

    final rawPages = json['pages_deverrouillees'];
    final pages = rawPages is List && rawPages.isNotEmpty
        ? rawPages.map((e) => e == true).toList()
        : <bool>[true, false, false, false, false];
    pages[0] = true; // La page 1 reste toujours accessible

    final pageCouranteBrute = (json['page_courante'] as num?)?.toInt() ?? 0;

    return ProgressionChapitre1(
      etape: ((json['etape'] as num?)?.toInt() ?? 0).clamp(0, 6),
      nombreErreurs: ((json['nombre_erreurs'] as num?)?.toInt() ?? 0).clamp(0, 999999),
      boutonsActifs: boutons,
      pagesDeverrouillees: pages,
      pageCourante: pageCouranteBrute.clamp(0, pages.length - 1),
    );
  }
}

class ProgressionChapitre2 {
  final int etape;
  final int nombreErreurs;
  final bool tiroirOuvert;
  final bool notionRecue;

  const ProgressionChapitre2({
    required this.etape,
    required this.nombreErreurs,
    required this.tiroirOuvert,
    required this.notionRecue,
  });

  factory ProgressionChapitre2.initial() => const ProgressionChapitre2(
        etape: 0,
        nombreErreurs: 0,
        tiroirOuvert: false,
        notionRecue: false,
      );

  Map<String, dynamic> toJson() => {
        'etape': etape,
        'nombre_erreurs': nombreErreurs,
        'tiroir_ouvert': tiroirOuvert,
        'notion_recue': notionRecue,
      };

  factory ProgressionChapitre2.fromJson(Map<String, dynamic>? json) {
    if (json == null) return ProgressionChapitre2.initial();

    return ProgressionChapitre2(
      etape: ((json['etape'] as num?)?.toInt() ?? 0).clamp(0, 5),
      nombreErreurs: ((json['nombre_erreurs'] as num?)?.toInt() ?? 0).clamp(0, 999999),
      tiroirOuvert: json['tiroir_ouvert'] == true,
      notionRecue: json['notion_recue'] == true,
    );
  }
}

class EtatSauvegardeJoueur {
  final String sessionId;
  final RoleJoueur role;
  final PhaseJeu phase;
  final DateTime? updatedAt;
  final ProgressionChapitre1 chapitre1;
  final ProgressionChapitre2 chapitre2;

  const EtatSauvegardeJoueur({
    required this.sessionId,
    required this.role,
    required this.phase,
    this.updatedAt,
    required this.chapitre1,
    required this.chapitre2,
  });

  Map<String, dynamic> toJson() => {
        'session_id': sessionId,
        'role': role.name,
        'phase': phase.name,
        if (updatedAt != null) 'updated_at': updatedAt!.toIso8601String(),
        'chapitre1': chapitre1.toJson(),
        'chapitre2': chapitre2.toJson(),
      };

  factory EtatSauvegardeJoueur.fromJson(Map<String, dynamic> json) {
    final roleStr = json['role'] as String?;
    final role = RoleJoueur.values.firstWhere(
      (r) => r.name == roleStr,
      orElse: () => RoleJoueur.passe,
    );

    final phaseStr = json['phase'] as String?;
    final phase = PhaseJeu.values.firstWhere(
      (p) => p.name == phaseStr,
      orElse: () => PhaseJeu.chapitre1,
    );

    final updatedAtStr = json['updated_at'] as String?;
    final parsedDate =
        updatedAtStr != null ? DateTime.tryParse(updatedAtStr) : null;

    return EtatSauvegardeJoueur(
      sessionId: (json['session_id'] as String?) ?? '',
      role: role,
      phase: phase,
      updatedAt: parsedDate,
      chapitre1: ProgressionChapitre1.fromJson(
        json['chapitre1'] as Map<String, dynamic>?,
      ),
      chapitre2: ProgressionChapitre2.fromJson(
        json['chapitre2'] as Map<String, dynamic>?,
      ),
    );
  }
}