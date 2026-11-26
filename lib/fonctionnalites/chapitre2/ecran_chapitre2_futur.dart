import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../partage/modeles/scenario_objet.dart';
import '../../partage/services/leaderboard_service.dart';
import '../../partage/services/question_service.dart';
import '../../partage/widgets/chronometre.dart';
import 'constantes_chapitre2.dart';

class EcranChapitre2Futur extends StatefulWidget {
  const EcranChapitre2Futur({super.key});

  @override
  State<EcranChapitre2Futur> createState() => _EcranChapitre2FuturState();
}

class _EcranChapitre2FuturState extends State<EcranChapitre2Futur> {
  static const double _imageWidth = 821;
  static const double _imageHeight = 1915;
  static const double _zoom = 1.7;

  // ── Clés de persistance ──
  static const _cleDebut = 'ch2_futur_debut';
  static const _cleEtape = 'ch2_futur_etape';
  static const _cleErreurs = 'ch2_futur_erreurs';
  static const _cleNotion = 'ch2_futur_notion';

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
    leaderboardService.enregistrerRouteEnCours('/chapitre2/futur');
    _chargerQuestions();
    _chargerProgression();
  }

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

  // ── Persistance ──

  Future<void> _chargerProgression() async {
    final prefs = await SharedPreferences.getInstance();
    final debutSauvegarde = prefs.getInt(_cleDebut);
    final debutActuel = await leaderboardService.chargerDebutPartie();
    if (debutSauvegarde != null && debutSauvegarde == debutActuel) {
      if (!mounted) return;
      setState(() {
        _etape = prefs.getInt(_cleEtape) ?? 0;
        _nombreErreurs = prefs.getInt(_cleErreurs) ?? 0;
        _notionRecue = prefs.getBool(_cleNotion) ?? false;
      });
    } else {
      _effacerProgression();
    }
  }

  Future<void> _sauvegarderProgression() async {
    final prefs = await SharedPreferences.getInstance();
    final debutActuel = await leaderboardService.chargerDebutPartie();
    await prefs.setInt(_cleDebut, debutActuel);
    await prefs.setInt(_cleEtape, _etape);
    await prefs.setInt(_cleErreurs, _nombreErreurs);
    await prefs.setBool(_cleNotion, _notionRecue);
  }

  Future<void> _effacerProgression() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_cleDebut);
    await prefs.remove(_cleEtape);
    await prefs.remove(_cleErreurs);
    await prefs.remove(_cleNotion);
  }

  // ── Logique de jeu ──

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
        _effacerProgression();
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
    _effacerProgression();
  }

  // ── Build ──

  @override
  Widget build(BuildContext context) {
    if (_chargementQuestions || _erreurQuestions != null) {
      return _ecranQuestions();
    }

    final termine = _etape >= _questions.length;
    final concept = termine ? null : _questions[_etape];

    return Scaffold(
      backgroundColor: Colors.black,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final imageScale = math.min(
            constraints.maxWidth / _imageWidth,
            constraints.maxHeight / _imageHeight,
          );
          final imageWidth = _imageWidth * imageScale;
          final imageHeight = _imageHeight * imageScale;
          final uiScale = (imageScale * _zoom).clamp(0.55, 1.0).toDouble();

          return Stack(
            fit: StackFit.expand,
            children: [
              Center(
                child: Transform.scale(
                  scale: _zoom,
                  child: SizedBox(
                    width: imageWidth,
                    height: imageHeight,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.asset(
                          'assets/images/futur/zoom_superieur.png',
                          fit: BoxFit.fill,
                        ),
                        Positioned(
                          left: 327 * imageScale,
                          top: 850 * imageScale,
                          width: 313 * imageScale,
                          height: 214 * imageScale,
                          child: Padding(
                            padding: EdgeInsets.all(6 * imageScale),
                            child: _ecranServeur(
                              concept: concept,
                              termine: termine,
                              scale: uiScale,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              // Bouton retour
              SafeArea(
                child: Align(
                  alignment: Alignment.topLeft,
                  child: machineAction(
                    tooltip: 'Retour au menu',
                    icone: Icons.arrow_back,
                    onPressed: termine && !_scoreEnvoiTermine
                        ? null
                        : () => context.go('/'),
                  ),
                ),
              ),
              // Chronomètre
              SafeArea(
                child: Align(
                  alignment: Alignment.topCenter,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Chronometre(
                      key: ValueKey(_resetCompteur),
                      actif: !termine,
                    ),
                  ),
                ),
              ),
              // Bouton réinitialiser
              SafeArea(
                child: Align(
                  alignment: Alignment.topRight,
                  child: machineAction(
                    tooltip: 'Réinitialiser mon parcours',
                    icone: Icons.restart_alt,
                    onPressed: _reinitialiser,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _ecranQuestions() {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_chargementQuestions)
                const CircularProgressIndicator()
              else ...[
                Text(
                  'Questions indisponibles${_erreurQuestions == null ? '' : '\n$_erreurQuestions'}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () {
                    setState(() {
                      _chargementQuestions = true;
                      _erreurQuestions = null;
                    });
                    _chargerQuestions();
                  },
                  icon: const Icon(Icons.refresh),
                  label: const Text('Réessayer'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _ecranServeur({
    required ConceptObjet? concept,
    required bool termine,
    required double scale,
  }) {
    if (termine) {
      return _ecranTexte(
        titre: 'ARCHITECTURE RESTAURÉE',
        contenu: 'Tous les modules sont configurés.',
        scale: scale,
        couleur: Colors.greenAccent,
      );
    }

    if (!_notionRecue) {
      return DecoratedBox(
        decoration: const BoxDecoration(color: Color(0xEF001015)),
        child: Padding(
          padding: EdgeInsets.all(7 * scale),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'CODE À DICTER AU PASSÉ',
                style: TextStyle(
                  color: cyanMachine,
                  fontSize: 10 * scale,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Center(
                child: Text(
                  concept!.code,
                  key: const ValueKey('code-a-dicter'),
                  style: TextStyle(
                    color: cyanMachine,
                    fontSize: 22 * scale,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
              Text(
                'BOÎTE ${_etape + 1} / ${_questions.length}  •  ERREURS $_nombreErreurs',
                style: TextStyle(color: Colors.white70, fontSize: 8 * scale),
              ),
              SizedBox(
                width: double.infinity,
                height: 25 * scale,
                child: Material(
                  color: cyanMachine,
                  child: InkWell(
                    key: const ValueKey('notion-recue'),
                    onTap: () {
                      setState(() {
                        _notionRecue = true;
                        _message = null;
                      });
                      _sauvegarderProgression();
                    },
                    child: Center(
                      child: Text(
                        'J\u2019AI REÇU LA NOTION DU PASSÉ',
                        maxLines: 1,
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 9 * scale,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return DecoratedBox(
      decoration: const BoxDecoration(color: Color(0xEF001015)),
      child: Padding(
        padding: EdgeInsets.all(5 * scale),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 12 * scale,
              child: texteAjuste(
                'CONFIGURER  /  ${concept!.objet}',
                style: TextStyle(
                  color: orangeMachine,
                  fontSize: 10 * scale,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            SizedBox(height: 2 * scale),
            SizedBox(
              height: 25 * scale,
              child: texteAjuste(
                concept.consigne,
                style: TextStyle(color: Colors.white70, fontSize: 9 * scale),
              ),
            ),
            SizedBox(height: 3 * scale),
            Expanded(
              child: Column(
                children: List.generate(concept.choix.length, (index) {
                  final choix = concept.choix[index];
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 1 * scale),
                      child: Material(
                        color: Colors.white.withValues(alpha: 0.08),
                        child: InkWell(
                          key: ValueKey('configuration-$index'),
                          onTap: _verificationEnCours
                              ? null
                              : () => _configurer(choix),
                          child: Container(
                            width: double.infinity,
                            alignment: Alignment.centerLeft,
                            padding: EdgeInsets.symmetric(
                              horizontal: 5 * scale,
                            ),
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: cyanMachine.withValues(alpha: 0.4),
                              ),
                            ),
                            child: Padding(
                              padding: EdgeInsets.all(2 * scale),
                              child: texteAjuste(
                                choix,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 9 * scale,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
            if (_message != null)
              SizedBox(
                height: 11 * scale,
                child: texteAjuste(
                  _message!,
                  style: TextStyle(
                    color: _message!.contains('incorrecte')
                        ? Colors.redAccent
                        : cyanMachine,
                    fontSize: 8 * scale,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _ecranTexte({
    required String titre,
    required String contenu,
    required double scale,
    required Color couleur,
  }) {
    return DecoratedBox(
      decoration: const BoxDecoration(color: Color(0xEF001015)),
      child: Padding(
        padding: EdgeInsets.all(8 * scale),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            texteAjuste(
              titre,
              textAlign: TextAlign.center,
              alignment: Alignment.center,
              style: TextStyle(
                color: couleur,
                fontSize: 10 * scale,
                fontWeight: FontWeight.bold,
              ),
            ),
            texteAjuste(
              '$contenu\nErreurs : $_nombreErreurs',
              textAlign: TextAlign.center,
              alignment: Alignment.center,
              style: TextStyle(
                color: couleur,
                fontSize: 13 * scale,
                fontWeight: FontWeight.bold,
              ),
            ),
            texteAjuste(
              !_scoreEnvoiTermine
                  ? 'ENVOI DU TEMPS...'
                  : _scoreEnvoiReussi
                  ? 'TEMPS ENREGISTRÉ'
                  : 'TEMPS NON SYNCHRONISÉ',
              textAlign: TextAlign.center,
              alignment: Alignment.center,
              style: TextStyle(
                color: _scoreEnvoiReussi ? cyanMachine : Colors.white70,
                fontSize: 9 * scale,
              ),
            ),
            if (!_scoreEnvoiReussi && _erreurScore != null)
              texteAjuste(
                _erreurScore!,
                textAlign: TextAlign.center,
                alignment: Alignment.center,
                style: TextStyle(color: Colors.redAccent, fontSize: 7 * scale),
              ),
            if (_scoreEnvoiTermine && !_scoreEnvoiReussi)
              SizedBox(
                width: double.infinity,
                height: 24 * scale,
                child: OutlinedButton.icon(
                  onPressed: _synchroniserScore,
                  icon: const Icon(Icons.refresh, size: 14),
                  label: Text(
                    'RÉESSAYER',
                    style: TextStyle(fontSize: 8 * scale),
                  ),
                ),
              ),
            SizedBox(
              width: double.infinity,
              height: 26 * scale,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: couleur,
                  foregroundColor: Colors.black,
                  padding: EdgeInsets.zero,
                ),
                onPressed: _scoreEnvoiTermine ? () => context.go('/') : null,
                child: Text(
                  'RETOUR AU MENU PRINCIPAL',
                  style: TextStyle(
                    fontSize: 9 * scale,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
