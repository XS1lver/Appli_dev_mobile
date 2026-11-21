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
  /// Chaque étape validée révèle un code pour déverrouiller la page suivante du manuel.
  /// Index 0 = code affiché quand l'étape 1 est validée → déverrouille la page 2 du futur, etc.
  static const List<String> _codesDeverrouillage = [
    '↑ ↑ ↓',       // Étape 1 validée → déverrouille page 2
    '← → ←',       // Étape 2 validée → déverrouille page 3
    '↓ ↑ ↓',       // Étape 3 validée → déverrouille page 4
    '→ → ↑',       // Étape 4 validée → déverrouille page 5
  ];

  @override
  ScenarioDemarrageState build() => const ScenarioDemarrageState(
    boutonsActifs: [
      false,
      false,
      false,
      false,
      false,
      false,
      false,
      false,
      false,
      false,
      false,
      false,
      false,
      false,
      false,
      false,
      false,
      false,
      false,
      false,
      false,
      false,
      false,
      false,
      false,
      false,
      false,
      false,
      false,
      false,
      false,
      false,
      false,
      false,
      false,
      false,
      false,
      false,
    ],
    etape: 0,
    nombreErreurs: 0,
    code: 'ERR-00',
    message: 'En attente des commandes de démarrage.',
    dernierEvenement: 'AUCUNE COMMANDE',
  );

  void manipulerBouton(int index) {
    final boutonsActifs = [...state.boutonsActifs];
    boutonsActifs[index] = !boutonsActifs[index];
    final evenement =
        'COMMANDE ${index + 1} ${boutonsActifs[index] ? "ACTIVÉE" : "RELÂCHÉE"}';

    if (!boutonsActifs[index]) {
      state = ScenarioDemarrageState(
        boutonsActifs: boutonsActifs,
        etape: state.etape,
        nombreErreurs: state.nombreErreurs,
        code: state.code,
        message: state.message,
        dernierEvenement: evenement,
      );
      return;
    }

    if (state.etape == _sequence.length) {
      state = ScenarioDemarrageState(
        boutonsActifs: boutonsActifs,
        etape: state.etape,
        nombreErreurs: state.nombreErreurs,
        code: state.code,
        message: 'Unité opérationnelle. Commande enregistrée sans effet.',
        dernierEvenement: evenement,
      );
      return;
    }

    if (index == _sequence[state.etape] && boutonsActifs[index]) {
      final etape = state.etape + 1;
      // Si l'étape validée a un code de déverrouillage associé, l'inclure
      final String? codeDeverrouillage =
          state.etape < _codesDeverrouillage.length
              ? _codesDeverrouillage[state.etape]
              : null;
      state = ScenarioDemarrageState(
        boutonsActifs: boutonsActifs,
        etape: etape,
        nombreErreurs: state.nombreErreurs,
        code: _codes[state.etape],
        message: _messages[state.etape],
        dernierEvenement: evenement,
        codeDeverrouillage: codeDeverrouillage,
      );
      return;
    }

    state = ScenarioDemarrageState(
      boutonsActifs: List.filled(38, false),
      etape: 0,
      nombreErreurs: state.nombreErreurs + 1,
      code: 'ERR-01',
      message: 'Commande inattendue. Reprenez la procédure au début.',
      dernierEvenement: evenement,
    );
  }
}
