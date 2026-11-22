import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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

  static String _codePourEtape(int etape) {
    if (etape >= 6) return _codesDeverrouillage[3];
    if (etape >= 4) return _codesDeverrouillage[2];
    if (etape >= 2) return _codesDeverrouillage[1];
    return _codesDeverrouillage[0];
  }

  @override
  ScenarioDemarrageState build() => ScenarioDemarrageState(
    boutonsActifs: List.filled(38, false),
    etape: 0,
    nombreErreurs: 0,
    code: 'ERR-00',
    message: 'En attente des commandes de démarrage.',
    dernierEvenement: 'AUCUNE COMMANDE',
    codeDeverrouillage: _codesDeverrouillage[0],
  );

  void manipulerBouton(int index) {
    if (_sequence.take(state.etape).contains(index)){
      return;
    }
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
      return;
    }

    // Commande incorrecte : réinitialisation et retour haptique
    HapticFeedback.heavyImpact();
    state = ScenarioDemarrageState(
      boutonsActifs: List.filled(38, false),
      etape: 0,
      nombreErreurs: state.nombreErreurs + 1,
      code: 'ERR-01',
      message: 'Commande inattendue. Reprenez la procédure au début.',
      dernierEvenement: 'ERREUR : COMMANDE INATTENDUE',
      codeDeverrouillage: _codesDeverrouillage[0],
    );
  }

  void reinitialiser() {
    state = build();
  }
}
