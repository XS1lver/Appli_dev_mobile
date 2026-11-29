import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'scenario_chapitre1.dart';
import '../services/chapitre1_service.dart';
import '../../../partage/services/leaderboard_service.dart';

/// Provider Riverpod partagé entre le panneau supérieur (diagnostic) et le
/// panneau inférieur (boutons) : dès que l'état change, les deux écrans se
/// mettent à jour automatiquement.
final scenarioDemarrageProvider =
    NotifierProvider<ScenarioDemarrageNotifier, ScenarioDemarrageState>(
      ScenarioDemarrageNotifier.new,
    );

/// Représente tout ce qui est affiché à un instant donné sur la machine du Passé.
class ScenarioDemarrageState {
  /// Liste de booléens : `true` si le bouton correspondant est allumé en vert.
  final List<bool> boutonsActifs;

  /// Numéro de l'étape actuelle (de 0 jusqu'au nombre total d'étapes).
  final int etape;

  /// Compteur d'erreurs commises depuis le début du Chapitre 1.
  final int nombreErreurs;

  /// Code d'état affiché en gros sur l'écran de diagnostic (ex: ERR-01, OK-01).
  final String code;

  /// Message d'aide ou d'alerte affiché sous le code.
  final String message;

  /// Trace textuelle de la dernière action effectuée par le joueur.
  final String dernierEvenement;

  /// Code à communiquer au futur quand une étape est validée.
  final String? codeDeverrouillage;

  /// Indique si la configuration initiale est en train de charger.
  final bool chargement;

  /// Bloque les clics pendant qu'on attend la réponse du serveur.
  final bool verificationEnCours;

  /// Message d'erreur si le serveur est injoignable au démarrage.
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

/// Contrôleur qui gère la logique du démarrage de la machine dans le Passé :
/// chargement depuis le serveur, sauvegarde locale sur le téléphone, et
/// vérification de chaque appui sur un bouton.
class ScenarioDemarrageNotifier extends Notifier<ScenarioDemarrageState> {
  // Clés utilisées pour sauvegarder l'avancement dans la mémoire du téléphone.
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

  /// Fabrique un état de départ vierge (tous les boutons éteints, étape 0).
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
    // Lance le chargement juste après l'initialisation du provider.
    Future.microtask(chargerConfiguration);
    return _etatInitial(chargement: true);
  }

  /// Récupère la clé de déverrouillage associée à une étape donnée.
  String? _codePourEtape(int etape) {
    final donnees = _donnees;
    if (donnees == null) return null;
    final index = donnees.codeDeverrouillageParEtape[etape];
    return donnees.codesDeverrouillage[index];
  }

  /// Télécharge le scénario depuis le serveur puis restaure une éventuelle sauvegarde.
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

  /// Restaure la partie si l'horodatage correspond à la partie en cours,
  /// sinon nettoie l'ancienne sauvegarde.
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

  /// Enregistre localement l'état courant pour ne rien perdre si l'appli se ferme.
  Future<void> _sauvegarderProgression(ScenarioDemarrageState etat) async {
    final prefs = await SharedPreferences.getInstance();
    final debutActuel = await leaderboardService.chargerDebutPartie();
    await prefs.setInt(_cleDebut, debutActuel);
    await prefs.setInt(_cleEtape, etat.etape);
    await prefs.setInt(_cleErreurs, etat.nombreErreurs);
    // Stocke la liste de booléens sous forme de chaîne de '1' et de '0'.
    await prefs.setString(
      _cleBoutons,
      etat.boutonsActifs.map((b) => b ? '1' : '0').join(),
    );
    await prefs.setString(_cleCode, etat.code);
    await prefs.setString(_cleMessage, etat.message);
    await prefs.setString(_cleEvenement, etat.dernierEvenement);
  }

  /// Supprime les données locales du Chapitre 1 Passé.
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

  /// Appelée quand le joueur appuie sur le bouton numéro [index].
  Future<void> manipulerBouton(int index) async {
    final donnees = _donnees;
    // On ignore le clic si la config n'est pas prête ou qu'une requête est déjà en cours.
    if (donnees == null ||
        state.chargement ||
        state.erreurChargement != null ||
        state.verificationEnCours ||
        index < 0 ||
        index >= donnees.nombreBoutons) {
      return;
    }
    // Empêche de désactiver un bouton déjà validé lors d'une étape précédente.
    if (donnees.boutonsAActiver.take(state.etape).contains(index)) {
      return;
    }
    _aInteragi = true;
    final boutonsActifs = [...state.boutonsActifs];
    boutonsActifs[index] = !boutonsActifs[index];
    final evenement =
        'COMMANDE ${index + 1} ${boutonsActifs[index] ? "ACTIVÉE" : "RELÂCHÉE"}';

    // Si on désactive un bouton déjà enclenché, pas besoin d'interroger le serveur.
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

    // Si la séquence complète est déjà achevée, on affiche simplement le message final.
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

    // Passe en attente le temps que le serveur vérifie le bouton.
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
      // Bon bouton : on passe à l'étape suivante et on débloque la clé suivante.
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
      // Mauvais bouton : grosse vibration, remise à zéro des boutons et +1 erreur.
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

  /// Remet la séquence à zéro (utilisé quand on lance une nouvelle partie).
  void reinitialiser() {
    _aInteragi = true;
    if (_donnees == null) return;
    state = _etatInitial();
    _effacerProgression();
  }
}
