import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'scenario_chapitre1.dart';
import '../services/chapitre1_service.dart';
import '../../../partage/services/leaderboard_service.dart';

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
  final String?
  codeDeverrouillage; // Code à communiquer au futur quand une étape est validée
  final bool chargement;
  final bool verificationEnCours;
  final String? erreurChargement;

  const ScenarioDemarrageState({
    required this.boutonsActifs,
    required this.etape,
    required this.nombreErreurs,
    required this.code,
    required this.message,
    required this.dernierEvenement,
    this.codeDeverrouillage,
    this.chargement = false,
    this.verificationEnCours = false,
    this.erreurChargement,
  });
}

class ScenarioDemarrageNotifier extends Notifier<ScenarioDemarrageState> {
  static const _cleDebut = 'ch1_passe_debut';
  static const _cleEtape = 'ch1_passe_etape';
  static const _cleErreurs = 'ch1_passe_erreurs';
  static const _cleBoutons = 'ch1_passe_boutons';
  static const _cleCode = 'ch1_passe_code';
  static const _cleMessage = 'ch1_passe_message';
  static const _cleEvenement = 'ch1_passe_evenement';

  bool _aInteragi = false;
  ScenarioChapitre1? _donnees;

  int get nombreEtapes => _donnees?.boutonsAActiver.length ?? 0;

  ScenarioDemarrageState _etatInitial({
    bool chargement = false,
    String? erreurChargement,
  }) => ScenarioDemarrageState(
    boutonsActifs: List.filled(_donnees?.nombreBoutons ?? 0, false),
    etape: 0,
    nombreErreurs: 0,
    code: _donnees?.codeInitial ?? '',
    message: _donnees?.messageInitial ?? '',
    dernierEvenement: 'AUCUNE COMMANDE',
    codeDeverrouillage: _codePourEtape(0),
    chargement: chargement,
    erreurChargement: erreurChargement,
  );

  @override
  ScenarioDemarrageState build() {
    _aInteragi = false;
    Future.microtask(chargerConfiguration);
    return _etatInitial(chargement: true);
  }

  String? _codePourEtape(int etape) {
    final donnees = _donnees;
    if (donnees == null) return null;
    final index = donnees.codeDeverrouillageParEtape[etape];
    return donnees.codesDeverrouillage[index];
  }

  Future<void> chargerConfiguration() async {
    state = _etatInitial(chargement: true);
    try {
      _donnees = await chapitre1Service.charger();
      if (!ref.mounted) return;
      state = _etatInitial();
      await _chargerProgression();
    } catch (error) {
      if (!ref.mounted) return;
      state = _etatInitial(erreurChargement: error.toString());
    }
  }

  Future<void> _chargerProgression() async {
    final prefs = await SharedPreferences.getInstance();
    final debutSauvegarde = prefs.getInt(_cleDebut);
    final debutActuel = await leaderboardService.chargerDebutPartie();
    if (_aInteragi || !ref.mounted) return;

    if (debutSauvegarde != null && debutSauvegarde == debutActuel) {
      final boutonsStr = prefs.getString(_cleBoutons);
      if (boutonsStr != null && boutonsStr.length == _donnees!.nombreBoutons) {
        final etape = (prefs.getInt(_cleEtape) ?? 0).clamp(0, nombreEtapes);
        state = ScenarioDemarrageState(
          boutonsActifs: boutonsStr.split('').map((c) => c == '1').toList(),
          etape: etape,
          nombreErreurs: prefs.getInt(_cleErreurs) ?? 0,
          code: prefs.getString(_cleCode) ?? 'ERR-00',
          message:
              prefs.getString(_cleMessage) ??
              'En attente des commandes de démarrage.',
          dernierEvenement: prefs.getString(_cleEvenement) ?? 'AUCUNE COMMANDE',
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

  Future<void> manipulerBouton(int index) async {
    final donnees = _donnees;
    if (donnees == null ||
        state.chargement ||
        state.erreurChargement != null ||
        state.verificationEnCours ||
        index < 0 ||
        index >= donnees.nombreBoutons) {
      return;
    }
    if (donnees.boutonsAActiver.take(state.etape).contains(index)) {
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
    if (state.etape == donnees.boutonsAActiver.length) {
      state = ScenarioDemarrageState(
        boutonsActifs: boutonsActifs,
        etape: state.etape,
        nombreErreurs: state.nombreErreurs,
        code: state.code,
        message: donnees.messageTermine,
        dernierEvenement: evenement,
        codeDeverrouillage: state.codeDeverrouillage,
      );
      _sauvegarderProgression(state);
      return;
    }

    state = ScenarioDemarrageState(
      boutonsActifs: boutonsActifs,
      etape: state.etape,
      nombreErreurs: state.nombreErreurs,
      code: state.code,
      message: state.message,
      dernierEvenement: evenement,
      codeDeverrouillage: state.codeDeverrouillage,
      verificationEnCours: true,
    );

    var correct = false;
    try {
      correct = await chapitre1Service.verifierBouton(
        etape: state.etape,
        bouton: index,
      );
    } catch (_) {
      if (!ref.mounted) return;
      boutonsActifs[index] = false;
      state = ScenarioDemarrageState(
        boutonsActifs: boutonsActifs,
        etape: state.etape,
        nombreErreurs: state.nombreErreurs,
        code: state.code,
        message: 'Commande non vérifiée. Serveur indisponible.',
        dernierEvenement: evenement,
        codeDeverrouillage: state.codeDeverrouillage,
      );
      return;
    }

    if (!ref.mounted) return;
    if (correct) {
      final etapeActuelle = state.etape;
      final nouvelleEtape = etapeActuelle + 1;
      state = ScenarioDemarrageState(
        boutonsActifs: boutonsActifs,
        etape: nouvelleEtape,
        nombreErreurs: state.nombreErreurs,
        code: donnees.codesEtapes[etapeActuelle],
        message: donnees.messagesEtapes[etapeActuelle],
        dernierEvenement: evenement,
        codeDeverrouillage: _codePourEtape(nouvelleEtape),
      );
    } else {
      HapticFeedback.heavyImpact();
      state = ScenarioDemarrageState(
        boutonsActifs: List.filled(donnees.nombreBoutons, false),
        etape: 0,
        nombreErreurs: state.nombreErreurs + 1,
        code: donnees.codeErreur,
        message: donnees.messageErreur,
        dernierEvenement: 'ERREUR : COMMANDE INATTENDUE',
        codeDeverrouillage: _codePourEtape(0),
      );
    }
    _sauvegarderProgression(state);
  }

  void reinitialiser() {
    _aInteragi = true;
    if (_donnees == null) return;
    state = _etatInitial();
    _effacerProgression();
  }
}
