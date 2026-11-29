import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../noyau/theme/couleurs_epoques.dart';
import '../../../partage/services/audio_service.dart';
import '../../../partage/services/leaderboard_service.dart';
import '../modeles/scenario_objet.dart';
import '../services/persistance_chapitre2.dart';
import '../services/question_service.dart';
import '../widgets/cadre_machine_chapitre2.dart';
import '../widgets/panneau_fin_chapitre2.dart';
import 'panneau_code_futur.dart';
import 'panneau_configuration_futur.dart';

/// Écran principal du joueur du Futur au Chapitre 2 ("Exécutant des objets").
///
/// Déroulement d'une étape :
/// 1. Le joueur voit un code à dicter au Passé ([PanneauCodeFutur]).
/// 2. Une fois la notion expliquée par le Passé, il clique sur "J'ai reçu la notion"
///    et répond au QCM de configuration de l'objet ([PanneauConfigurationFutur]).
/// 3. Une fois toutes les boîtes configurées, le temps est envoyé au classement.
class EcranChapitre2Futur extends ConsumerStatefulWidget {
  const EcranChapitre2Futur({super.key});

  @override
  ConsumerState<EcranChapitre2Futur> createState() =>
      _EcranChapitre2FuturState();
}

class _EcranChapitre2FuturState extends ConsumerState<EcranChapitre2Futur> {
  // Dimensions de l'image `zoom_superieur.png` et niveau de zoom appliqué.
  static const double _imageWidth = 821;
  static const double _imageHeight = 1915;
  static const double _zoom = 1.7;

  // Outil de sauvegarde locale propre au Futur du Chapitre 2.
  static const _persistance = PersistanceChapitre2(
    prefixe: 'ch2_futur',
    nomDrapeau: 'notion',
  );

  int _etape = 0;
  int _nombreErreurs = 0;
  bool _notionRecue = false;
  bool _scoreEnvoiTermine = false;
  bool _scoreEnvoiReussi = false;
  String? _erreurScore;
  String? _message;
  int _resetCompteur = 0;
  List<ConceptObjet> _questions = [];
  bool _chargementQuestions = true;
  bool _verificationEnCours = false;
  String? _erreurQuestions;

  @override
  void initState() {
    super.initState();
    // S'assure que la musique + le bruit de fond "Futur" (serveurs) jouent bien.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref
            .read(audioServiceProvider)
            .demarrerAmbiance(bruitFond: BruitFond.futur);
      }
    });
    // Mémorise cette route pour pouvoir reprendre la partie depuis le menu.
    leaderboardService.enregistrerRouteEnCours('/chapitre2/futur');
    _chargerQuestions();
    _chargerProgression();
  }

  /// Télécharge les énigmes du Chapitre 2 depuis le serveur.
  Future<void> _chargerQuestions() async {
    try {
      final questions = await questionService.chargerQuestions();
      if (!mounted) return;
      setState(() {
        _questions = questions;
        _chargementQuestions = false;
        _erreurQuestions = null;
        if (_etape > questions.length) _etape = questions.length;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _chargementQuestions = false;
        _erreurQuestions = error.toString();
      });
    }
  }

  /// Restaure la progression sauvegardée pour cette partie si elle existe.
  Future<void> _chargerProgression() async {
    final etat = await _persistance.charger();
    if (!mounted || etat == null) return;
    setState(() {
      _etape = etat.etape;
      _nombreErreurs = etat.nombreErreurs;
      _notionRecue = etat.drapeau;
    });
  }

  /// Enregistre localement l'état courant du Chapitre 2 Futur.
  Future<void> _sauvegarderProgression() {
    return _persistance.sauvegarder(
      etape: _etape,
      nombreErreurs: _nombreErreurs,
      drapeau: _notionRecue,
    );
  }

  /// Vérifie auprès du serveur si la réponse [choix] choisie par le joueur est juste.
  Future<void> _configurer(String choix) async {
    if (_verificationEnCours) return;
    final question = _questions[_etape];
    setState(() => _verificationEnCours = true);
    var correct = false;
    try {
      correct = await questionService.verifierReponse(
        questionId: question.id,
        type: 'choice',
        answer: choix,
      );
    } catch (_) {
      if (mounted) {
        setState(
          () => _message =
              'Réponse non vérifiée. Vérifiez la connexion au serveur.',
        );
      }
      return;
    } finally {
      if (mounted) setState(() => _verificationEnCours = false);
    }
    if (!mounted) return;

    if (correct) {
      final partieTerminee = _etape + 1 >= _questions.length;
      setState(() {
        _etape++;
        _notionRecue = false;
        _message = 'Boîte configurée. Dictez le prochain code au Passé.';
      });
      if (partieTerminee) {
        _persistance.effacer();
        await leaderboardService.effacerRouteEnCours();
        await _synchroniserScore();
      } else {
        _sauvegarderProgression();
      }
    } else {
      setState(() {
        _nombreErreurs++;
        _message = 'Configuration incorrecte. Écoutez à nouveau le Passé.';
      });
      _sauvegarderProgression();
    }
  }

  /// Envoie le temps final au serveur de classement.
  Future<void> _synchroniserScore() async {
    if (mounted) {
      setState(() {
        _scoreEnvoiTermine = false;
        _erreurScore = null;
      });
    }
    var envoiReussi = false;
    try {
      envoiReussi = await leaderboardService.terminerPartie();
    } catch (_) {
      envoiReussi = false;
    }
    if (!mounted) return;
    setState(() {
      _scoreEnvoiTermine = true;
      _scoreEnvoiReussi = envoiReussi;
      _erreurScore = envoiReussi ? null : leaderboardService.derniereErreur;
    });
  }

  /// Remet le Chapitre 2 et le chronomètre à zéro.
  Future<void> _reinitialiser() async {
    await leaderboardService.demarrerPartie();
    if (!mounted) return;
    setState(() {
      _etape = 0;
      _nombreErreurs = 0;
      _notionRecue = false;
      _message = null;
      _scoreEnvoiTermine = false;
      _scoreEnvoiReussi = false;
      _erreurScore = null;
      _resetCompteur++;
    });
    _persistance.effacer();
  }

  @override
  Widget build(BuildContext context) {
    if (_chargementQuestions || _erreurQuestions != null) {
      return EcranChargementChapitre2(
        chargement: _chargementQuestions,
        erreur: _erreurQuestions,
        couleurFond: fondEcranFutur,
        onReessayer: () {
          setState(() {
            _chargementQuestions = true;
            _erreurQuestions = null;
          });
          _chargerQuestions();
        },
      );
    }

    final termine = _etape >= _questions.length;

    return CadreMachineChapitre2(
      largeurImage: _imageWidth,
      hauteurImage: _imageHeight,
      zoom: _zoom,
      cheminImage: 'assets/images/futur/zoom_superieur.png',
      couleurFond: fondEcranFutur,
      zoneEcran: (_, _, s) => Rect.fromLTWH(327 * s, 850 * s, 313 * s, 214 * s),
      paddingZone: (imageScale) => 6 * imageScale,
      partieTerminee: termine,
      scoreEnvoiTermine: _scoreEnvoiTermine,
      resetCompteur: _resetCompteur,
      onReinitialiser: _reinitialiser,
      builderEcran: (uiScale) {
        if (termine) {
          return PanneauFinChapitre2(
            titre: 'ARCHITECTURE RESTAURÉE',
            sousTitre: 'Tous les modules sont configurés.',
            nombreErreurs: _nombreErreurs,
            scoreEnvoiTermine: _scoreEnvoiTermine,
            scoreEnvoiReussi: _scoreEnvoiReussi,
            erreurScore: _erreurScore,
            scale: uiScale,
            couleurAccent: Colors.greenAccent,
            couleurFond: const Color(0xEF001015),
            onReessayerSync: _synchroniserScore,
            onRetourMenu: () => context.go('/'),
          );
        }
        final concept = _questions[_etape];
        if (!_notionRecue) {
          return PanneauCodeFutur(
            etape: _etape,
            totalEtapes: _questions.length,
            nombreErreurs: _nombreErreurs,
            code: concept.code,
            scale: uiScale,
            onNotionRecue: () {
              setState(() {
                _notionRecue = true;
                _message = null;
              });
              _sauvegarderProgression();
            },
          );
        }
        return PanneauConfigurationFutur(
          concept: concept,
          message: _message,
          verificationEnCours: _verificationEnCours,
          scale: uiScale,
          onConfigurer: _configurer,
        );
      },
    );
  }
}
