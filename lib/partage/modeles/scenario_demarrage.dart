import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/leaderboard_service.dart';

final scenarioDemarrageProvider =
    NotifierProvider<ScenarioDemarrageNotifier, ScenarioDemarrageState>(
      ScenarioDemarrageNotifier.new,
    );

class ScenarioDemarrageState {
  final List<bool> boutonsActifs;
  final int etape;
  final int nombreErreurs;
  final String code;
  final String message;
  final String dernierEvenement;
  final String? codeDeverrouillage; // Code à communiquer au futur quand une étape est validée

  const ScenarioDemarrageState({
    required this.boutonsActifs,
    required this.etape,
    required this.nombreErreurs,
    required this.code,
    required this.message,
    required this.dernierEvenement,
    this.codeDeverrouillage,
  });
}

class ScenarioDemarrageNotifier extends Notifier<ScenarioDemarrageState> {
  static const int _nombreBoutons = 38;
  static const _cleDebut = 'ch1_passe_debut';
  static const _cleEtape = 'ch1_passe_etape';
  static const _cleErreurs = 'ch1_passe_erreurs';
  static const _cleBoutons = 'ch1_passe_boutons';
  static const _cleCode = 'ch1_passe_code';
  static const _cleMessage = 'ch1_passe_message';
  static const _cleEvenement = 'ch1_passe_evenement';

  static const List<int> _sequence = [0, 1, 16, 18, 28, 32];
  static const List<String> _codes = [
    'PWR-01',
    'PWR-02',
    'CAL-01',
    'CAL-OK',
    'KEY-01',
    'M-04 OK',
  ];
  static const List<String> _messages = [
    'Relais gauche armé. Activez le relais droit.',
    'Alimentation stable. Calibration des molettes.',
    'Axe gauche calibré. Pressez la molette droite.',
    'Calibration validée. Initialisation du clavier.',
    'Première touche reconnue. Confirmez à droite.',
    'Unité opérationnelle. Démarrage terminé.',
  ];

  /// Codes de déverrouillage que le passé communique au futur IRL.
  /// - Étape initiale (0-1) : '↑ ↑ ↓' pour déverrouiller la page 2 du futur (Alimentation).
  /// - Étape 2 validée (2-3) : '← → ←' pour déverrouiller la page 3 du futur (Calibration).
  /// - Étape 4 validée (4-5) : '↓ ↑ ↓' pour déverrouiller la page 4 du futur (Validation).
  /// - Étape 6 validée (6) : '→ → ↑' pour déverrouiller la page 5 du futur (Fin de procédure).
  static const List<String> _codesDeverrouillage = [
    '↑ ↑ ↓',
    '← → ←',
    '↓ ↑ ↓',
    '→ → ↑',
  ];

  bool _aInteragi = false;

  static String _codePourEtape(int etape) {
    if (etape >= 6) return _codesDeverrouillage[3];
    if (etape >= 4) return _codesDeverrouillage[2];
    if (etape >= 2) return _codesDeverrouillage[1];
    return _codesDeverrouillage[0];
  }

  ScenarioDemarrageState _etatInitial() => ScenarioDemarrageState(
    boutonsActifs: List.filled(_nombreBoutons, false),
    etape: 0,
    nombreErreurs: 0,
    code: 'ERR-00',
    message: 'En attente des commandes de démarrage.',
    dernierEvenement: 'AUCUNE COMMANDE',
    codeDeverrouillage: _codesDeverrouillage[0],
  );

  @override
  ScenarioDemarrageState build() {
    _aInteragi = false;
    Future.microtask(_chargerProgression);
    return _etatInitial();
  }

  Future<void> _chargerProgression() async {
    final prefs = await SharedPreferences.getInstance();
    final debutSauvegarde = prefs.getInt(_cleDebut);
    final debutActuel = await leaderboardService.chargerDebutPartie();
    if (_aInteragi || !ref.mounted) return;

    if (debutSauvegarde != null && debutSauvegarde == debutActuel) {
      final boutonsStr = prefs.getString(_cleBoutons);
      if (boutonsStr != null && boutonsStr.length == _nombreBoutons) {
        final etape = (prefs.getInt(_cleEtape) ?? 0).clamp(0, _sequence.length);
        state = ScenarioDemarrageState(
          boutonsActifs: boutonsStr.split('').map((c) => c == '1').toList(),
          etape: etape,
          nombreErreurs: prefs.getInt(_cleErreurs) ?? 0,
          code: prefs.getString(_cleCode) ?? 'ERR-00',
          message:
              prefs.getString(_cleMessage) ??
              'En attente des commandes de démarrage.',
          dernierEvenement:
              prefs.getString(_cleEvenement) ?? 'AUCUNE COMMANDE',
          codeDeverrouillage: _codePourEtape(etape),
        );
      }
    } else {
      await _effacerProgression();
    }
  }

  Future<void> _sauvegarderProgression(ScenarioDemarrageState etat) async {
    final prefs = await SharedPreferences.getInstance();
    final debutActuel = await leaderboardService.chargerDebutPartie();
    await prefs.setInt(_cleDebut, debutActuel);
    await prefs.setInt(_cleEtape, etat.etape);
    await prefs.setInt(_cleErreurs, etat.nombreErreurs);
    await prefs.setString(
      _cleBoutons,
      etat.boutonsActifs.map((b) => b ? '1' : '0').join(),
    );
    await prefs.setString(_cleCode, etat.code);
    await prefs.setString(_cleMessage, etat.message);
    await prefs.setString(_cleEvenement, etat.dernierEvenement);
  }

  Future<void> _effacerProgression() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_cleDebut);
    await prefs.remove(_cleEtape);
    await prefs.remove(_cleErreurs);
    await prefs.remove(_cleBoutons);
    await prefs.remove(_cleCode);
    await prefs.remove(_cleMessage);
    await prefs.remove(_cleEvenement);
  }

  void manipulerBouton(int index) {
    if (_sequence.take(state.etape).contains(index)) {
      return;
    }
    _aInteragi = true;
    final boutonsActifs = [...state.boutonsActifs];
    boutonsActifs[index] = !boutonsActifs[index];
    final evenement =
        'COMMANDE ${index + 1} ${boutonsActifs[index] ? "ACTIVÉE" : "RELÂCHÉE"}';

    // Si on désactive un bouton déjà enclenché
    if (!boutonsActifs[index]) {
      state = ScenarioDemarrageState(
        boutonsActifs: boutonsActifs,
        etape: state.etape,
        nombreErreurs: state.nombreErreurs,
        code: state.code,
        message: state.message,
        dernierEvenement: evenement,
        codeDeverrouillage: state.codeDeverrouillage,
      );
      _sauvegarderProgression(state);
      return;
    }

    // Si la séquence complète est déjà achevée
    if (state.etape == _sequence.length) {
      state = ScenarioDemarrageState(
        boutonsActifs: boutonsActifs,
        etape: state.etape,
        nombreErreurs: state.nombreErreurs,
        code: state.code,
        message: 'Unité opérationnelle. Commande enregistrée sans effet.',
        dernierEvenement: evenement,
        codeDeverrouillage: state.codeDeverrouillage,
      );
      _sauvegarderProgression(state);
      return;
    }

    // Commande attendue pour l'étape en cours
    if (index == _sequence[state.etape] && boutonsActifs[index]) {
      final nouvelleEtape = state.etape + 1;
      final codeDeverrouillage = _codePourEtape(nouvelleEtape);
      state = ScenarioDemarrageState(
        boutonsActifs: boutonsActifs,
        etape: nouvelleEtape,
        nombreErreurs: state.nombreErreurs,
        code: _codes[state.etape],
        message: _messages[state.etape],
        dernierEvenement: evenement,
        codeDeverrouillage: codeDeverrouillage,
      );
      _sauvegarderProgression(state);
      return;
    }

    // Commande incorrecte : réinitialisation et retour haptique
    HapticFeedback.heavyImpact();
    state = ScenarioDemarrageState(
      boutonsActifs: List.filled(_nombreBoutons, false),
      etape: 0,
      nombreErreurs: state.nombreErreurs + 1,
      code: 'ERR-01',
      message: 'Commande inattendue. Reprenez la procédure au début.',
      dernierEvenement: 'ERREUR : COMMANDE INATTENDUE',
      codeDeverrouillage: _codesDeverrouillage[0],
    );
    _sauvegarderProgression(state);
  }

  void reinitialiser() {
    _aInteragi = true;
    state = _etatInitial();
    _effacerProgression();
  }
}
