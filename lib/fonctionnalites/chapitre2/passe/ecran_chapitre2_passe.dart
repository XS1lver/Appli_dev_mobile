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
import 'clavier_code_passe.dart';
import 'panneau_concept_passe.dart';

/// Écran principal du joueur du Passé au Chapitre 2 ("Stratège des tiroirs").
///
/// Déroulement d'une étape :
/// 1. Le joueur saisit le code dicté par le Futur sur [ClavierCodePasse].
/// 2. Si le code est bon, le tiroir s'ouvre et affiche le concept objet ([PanneauConceptPasse]).
/// 3. Il dicte ce concept au Futur puis passe au tiroir suivant.
/// 4. Une fois les 5 tiroirs ouverts, le temps est envoyé au classement ([PanneauFinChapitre2]).
class EcranChapitre2Passe extends ConsumerStatefulWidget {
  const EcranChapitre2Passe({super.key});

  @override
  ConsumerState<EcranChapitre2Passe> createState() =>
      _EcranChapitre2PasseState();
}

class _EcranChapitre2PasseState extends ConsumerState<EcranChapitre2Passe> {
  // Dimensions originales de l'image de fond et niveau de zoom sur l'écran.
  static const double _imageWidth = 941;
  static const double _imageHeight = 1672;
  static const double _zoom = 1.2;

  // Outil de sauvegarde locale propre au Passé du Chapitre 2.
  static const _persistance = PersistanceChapitre2(
    prefixe: 'ch2_passe',
    nomDrapeau: 'tiroir',
  );

  int _etape = 0;
  int _nombreErreurs = 0;
  bool _tiroirOuvert = false;
  bool _scoreEnvoiTermine = false;
  bool _scoreEnvoiReussi = false;
  String? _erreurScore;
  String _saisie = '';
  String? _messageErreur;
  int _resetCompteur = 0;
  List<ConceptObjet> _questions = [];
  bool _chargementQuestions = true;
  bool _verificationEnCours = false;
  String? _erreurQuestions;

  @override
  void initState() {
    super.initState();
    // S'assure que la musique + le bruit de fond "Passé" jouent bien.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref
            .read(audioServiceProvider)
            .demarrerAmbiance(bruitFond: BruitFond.passe);
      }
    });
    // Mémorise cette route pour pouvoir reprendre la partie depuis le menu.
    leaderboardService.enregistrerRouteEnCours('/chapitre2/passe');
    _chargerQuestions();
    _chargerProgression();
  }

  /// Télécharge la liste des concepts/questions depuis le serveur.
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

  /// Restaure l'étape en cours si une sauvegarde existe pour cette partie.
  Future<void> _chargerProgression() async {
    final etat = await _persistance.charger();
    if (!mounted || etat == null) return;
    setState(() {
      _etape = etat.etape;
      _nombreErreurs = etat.nombreErreurs;
      _tiroirOuvert = etat.drapeau;
    });
  }

  /// Enregistre localement la progression actuelle.
  Future<void> _sauvegarderProgression() {
    return _persistance.sauvegarder(
      etape: _etape,
      nombreErreurs: _nombreErreurs,
      drapeau: _tiroirOuvert,
    );
  }

  /// Gère l'appui sur une touche du clavier (effacer, valider ou ajouter un caractère).
  Future<void> _toucherTouche(String touche) async {
    if (_verificationEnCours) return;
    if (touche == '⌫') {
      setState(() {
        if (_saisie.isNotEmpty) {
          _saisie = _saisie.substring(0, _saisie.length - 1);
        }
        _messageErreur = null;
      });
      return;
    }

    if (touche == 'OK') {
      await _validerCode();
      return;
    }

    // Les codes font exactement 7 caractères (ex: OBJ-101).
    if (_saisie.length < 7) {
      setState(() {
        _saisie += touche;
        _messageErreur = null;
      });
    }
  }

  /// Envoie le code saisi au serveur pour savoir s'il ouvre le tiroir actuel.
  Future<void> _validerCode() async {
    if (_saisie.length != 7) {
      setState(() => _messageErreur = 'Code incomplet');
      return;
    }

    setState(() => _verificationEnCours = true);
    var codeCorrect = false;
    try {
      codeCorrect = await questionService.verifierReponse(
        questionId: _questions[_etape].id,
        type: 'code',
        answer: _saisie,
      );
    } catch (_) {
      if (mounted) {
        setState(() {
          _messageErreur =
              'Code non vérifié. Vérifiez la connexion au serveur.';
        });
      }
      return;
    } finally {
      if (mounted) setState(() => _verificationEnCours = false);
    }
    if (!mounted) return;

    if (codeCorrect) {
      setState(() {
        _tiroirOuvert = true;
        _messageErreur = null;
        _saisie = '';
      });
      _sauvegarderProgression();
    } else {
      setState(() {
        _nombreErreurs++;
        _messageErreur = 'Code refusé. Vérifiez le code dicté.';
        _saisie = '';
      });
      _sauvegarderProgression();
    }
  }

  /// Passe au tiroir suivant (ou termine le chapitre et envoie le score si c'était le dernier).
  Future<void> _transmettreConcept() async {
    final partieTerminee = _etape + 1 >= _questions.length;
    setState(() {
      _tiroirOuvert = false;
      _messageErreur = null;
      if (_etape < _questions.length) _etape++;
    });
    if (partieTerminee) {
      _persistance.effacer();
      await leaderboardService.effacerRouteEnCours();
      await _synchroniserScore();
    } else {
      _sauvegarderProgression();
    }
  }

  /// Enregistre le temps final auprès du serveur de classement.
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
      _tiroirOuvert = false;
      _saisie = '';
      _messageErreur = null;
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
        couleurFond: fondEcranPasse,
        onReessayer: () {
          setState(() {
            _chargementQuestions = true;
            _erreurQuestions = null;
          });
          _chargerQuestions();
        },
      );
    }

    final partieTerminee = _etape >= _questions.length;

    return CadreMachineChapitre2(
      largeurImage: _imageWidth,
      hauteurImage: _imageHeight,
      zoom: _zoom,
      cheminImage: 'assets/images/passe/machine_passe_zoom_haut_v2.png',
      couleurFond: fondEcranPasse,
      zoneEcran: (w, h, _) =>
          Rect.fromLTWH(w * 0.15, h * 0.35, w * 0.515, h * 0.265),
      paddingZone: (imageScale) => 8 * imageScale,
      partieTerminee: partieTerminee,
      scoreEnvoiTermine: _scoreEnvoiTermine,
      resetCompteur: _resetCompteur,
      onReinitialiser: _reinitialiser,
      builderEcran: (uiScale) {
        if (partieTerminee) {
          return PanneauFinChapitre2(
            titre:
                'TOUS LES TIROIRS SONT OUVERTS\nLes cinq notions ont été transmises.',
            nombreErreurs: _nombreErreurs,
            scoreEnvoiTermine: _scoreEnvoiTermine,
            scoreEnvoiReussi: _scoreEnvoiReussi,
            erreurScore: _erreurScore,
            scale: uiScale,
            couleurAccent: orangeMachine,
            couleurFond: const Color(0xE9000B0D),
            afficherErreurEtRetry: false,
            onReessayerSync: _synchroniserScore,
            onRetourMenu: () => context.go('/'),
          );
        }
        if (_tiroirOuvert) {
          return PanneauConceptPasse(
            etape: _etape,
            totalEtapes: _questions.length,
            concept: _questions[_etape],
            scale: uiScale,
            scoreEnvoiTermine: _scoreEnvoiTermine,
            scoreEnvoiReussi: _scoreEnvoiReussi,
            erreurScore: _erreurScore,
            onReessayerSync: _synchroniserScore,
            onTransmettre: _transmettreConcept,
          );
        }
        return ClavierCodePasse(
          etape: _etape,
          totalEtapes: _questions.length,
          nombreErreurs: _nombreErreurs,
          saisie: _saisie,
          messageErreur: _messageErreur,
          scale: uiScale,
          onTouche: _toucherTouche,
        );
      },
    );
  }
}
