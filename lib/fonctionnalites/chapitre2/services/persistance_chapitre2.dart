import 'package:shared_preferences/shared_preferences.dart';

import '../../../partage/services/leaderboard_service.dart';

/// Données sauvegardées localement pour reprendre le Chapitre 2 où on s'est arrêté.
class EtatProgressionChapitre2 {
  /// Numéro de l'étape en cours (de 0 jusqu'au nombre de questions).
  final int etape;

  /// Nombre d'erreurs déjà commises au Chapitre 2.
  final int nombreErreurs;

  /// État intermédiaire de l'étape : tiroir ouvert (Passé) ou notion reçue (Futur).
  final bool drapeau;

  const EtatProgressionChapitre2({
    required this.etape,
    required this.nombreErreurs,
    required this.drapeau,
  });
}

/// Gère la sauvegarde locale de la progression d'un joueur au chapitre 2
/// grâce à [SharedPreferences].
///
/// Utilise un [prefixe] différent pour le Passé (`ch2_passe`) et le Futur
/// (`ch2_futur`) afin que les deux sauvegardes ne se mélangent jamais.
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

  /// Charge la progression si elle appartient bien à la partie actuelle,
  /// sinon efface l'ancienne sauvegarde devenue obsolète.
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

  /// Enregistre l'avancement courant dans la mémoire du téléphone.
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

  /// Supprime les données sauvegardées pour ce rôle au Chapitre 2.
  Future<void> effacer() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_cleDebut);
    await prefs.remove(_cleEtape);
    await prefs.remove(_cleErreurs);
    await prefs.remove(_cleDrapeau);
  }
}
