import 'package:shared_preferences/shared_preferences.dart';

import '../../../partage/services/leaderboard_service.dart';

class EtatProgressionChapitre2 {
  final int etape;
  final int nombreErreurs;
  final bool drapeau;

  const EtatProgressionChapitre2({
    required this.etape,
    required this.nombreErreurs,
    required this.drapeau,
  });
}

/// Gère la sauvegarde locale de la progression d'un joueur au chapitre 2.
class PersistanceChapitre2 {
  final String _cleDebut;
  final String _cleEtape;
  final String _cleErreurs;
  final String _cleDrapeau;

  const PersistanceChapitre2({
    required String prefixe,
    required String nomDrapeau,
  }) : _cleDebut = '${prefixe}_debut',
       _cleEtape = '${prefixe}_etape',
       _cleErreurs = '${prefixe}_erreurs',
       _cleDrapeau = '${prefixe}_$nomDrapeau';

  Future<EtatProgressionChapitre2?> charger() async {
    final prefs = await SharedPreferences.getInstance();
    final debutSauvegarde = prefs.getInt(_cleDebut);
    final debutActuel = await leaderboardService.chargerDebutPartie();
    if (debutSauvegarde != null && debutSauvegarde == debutActuel) {
      return EtatProgressionChapitre2(
        etape: prefs.getInt(_cleEtape) ?? 0,
        nombreErreurs: prefs.getInt(_cleErreurs) ?? 0,
        drapeau: prefs.getBool(_cleDrapeau) ?? false,
      );
    }
    await effacer();
    return null;
  }

  Future<void> sauvegarder({
    required int etape,
    required int nombreErreurs,
    required bool drapeau,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final debutActuel = await leaderboardService.chargerDebutPartie();
    await prefs.setInt(_cleDebut, debutActuel);
    await prefs.setInt(_cleEtape, etape);
    await prefs.setInt(_cleErreurs, nombreErreurs);
    await prefs.setBool(_cleDrapeau, drapeau);
  }

  Future<void> effacer() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_cleDebut);
    await prefs.remove(_cleEtape);
    await prefs.remove(_cleErreurs);
    await prefs.remove(_cleDrapeau);
  }
}
