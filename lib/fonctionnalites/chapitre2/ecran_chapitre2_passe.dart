import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../partage/modeles/scenario_objet.dart';
import '../../partage/services/leaderboard_service.dart';
import '../../partage/services/question_service.dart';
import '../../partage/widgets/chronometre.dart';
import 'constantes_chapitre2.dart';

class EcranChapitre2Passe extends StatefulWidget {
  const EcranChapitre2Passe({super.key});

  @override
  State<EcranChapitre2Passe> createState() => _EcranChapitre2PasseState();
}

class _EcranChapitre2PasseState extends State<EcranChapitre2Passe> {
  static const double _imageWidth = 941;
  static const double _imageHeight = 1672;
  static const double _zoom = 1.2;
  static const _touchKeys = [
    'O',
    'B',
    'J',
    '-',
    '1',
    '0',
    '2',
    '3',
    '4',
    '5',
    '6',
    '7',
    '8',
    '9',
    '⌫',
    'OK',
  ];

  // ── Clés de persistance ──
  static const _cleDebut = 'ch2_passe_debut';
  static const _cleEtape = 'ch2_passe_etape';
  static const _cleErreurs = 'ch2_passe_erreurs';
  static const _cleTiroir = 'ch2_passe_tiroir';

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
    leaderboardService.enregistrerRouteEnCours('/chapitre2/passe');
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
        _tiroirOuvert = prefs.getBool(_cleTiroir) ?? false;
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
    await prefs.setBool(_cleTiroir, _tiroirOuvert);
  }

  Future<void> _effacerProgression() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_cleDebut);
    await prefs.remove(_cleEtape);
    await prefs.remove(_cleErreurs);
    await prefs.remove(_cleTiroir);
  }

  // ── Logique de jeu ──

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
      if (_saisie.length != 7) {
        setState(() => _messageErreur = 'Code incomplet');
      } else {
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
      return;
    }

    if (_saisie.length < 7) {
      setState(() {
        _saisie += touche;
        _messageErreur = null;
      });
    }
  }

  Future<void> _transmettreConcept() async {
    final partieTerminee = _etape + 1 >= _questions.length;
    setState(() {
      _tiroirOuvert = false;
      _messageErreur = null;
      if (_etape < _questions.length) _etape++;
    });
    if (partieTerminee) {
      _effacerProgression();
      await leaderboardService.effacerRouteEnCours();
      await _synchroniserScore();
    } else {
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
      _tiroirOuvert = false;
      _saisie = '';
      _messageErreur = null;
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

    final partieTerminee = _etape >= _questions.length;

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
                          'assets/images/passe/machine_passe_zoom_haut_v2.png',
                          fit: BoxFit.fill,
                        ),
                        Positioned(
                          left: imageWidth * 0.15,
                          top: imageHeight * 0.35,
                          width: imageWidth * 0.515,
                          height: imageHeight * 0.265,
                          child: Padding(
                            padding: EdgeInsets.all(8 * imageScale),
                            child: partieTerminee
                                ? _ecranTermine(uiScale)
                                : _tiroirOuvert
                                ? _ecranConcept(_questions[_etape], uiScale)
                                : _ecranSaisie(uiScale),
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
                    onPressed: partieTerminee && !_scoreEnvoiTermine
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
                      actif: !partieTerminee,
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

  Widget _ecranSaisie(double scale) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xE9000B0D),
        border: Border.all(color: cyanMachine.withValues(alpha: 0.55)),
      ),
      child: Padding(
        padding: EdgeInsets.all(5 * scale),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: texteAjuste(
                    'TIROIR ${_etape + 1} / ${_questions.length}',
                    style: TextStyle(
                      color: cyanMachine,
                      fontSize: 10 * scale,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                SizedBox(width: 4 * scale),
                SizedBox(
                  width: 58 * scale,
                  child: texteAjuste(
                    'ERREURS $_nombreErreurs',
                    style: TextStyle(
                      color: Colors.white54,
                      fontSize: 9 * scale,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 2 * scale),
            Text(
              'SAISISSEZ LE CODE DICTÉ PAR LE FUTUR',
              style: TextStyle(color: Colors.white70, fontSize: 9 * scale),
            ),
            Text(
              _saisie.isEmpty ? '_ _ _ - _ _ _' : _saisie,
              key: const ValueKey('code-saisi'),
              maxLines: 1,
              style: TextStyle(
                color: _messageErreur == null ? cyanMachine : Colors.redAccent,
                fontSize: 19 * scale,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5 * scale,
              ),
            ),
            if (_messageErreur != null)
              SizedBox(
                height: 12 * scale,
                child: texteAjuste(
                  _messageErreur!,
                  style: TextStyle(
                    color: Colors.redAccent,
                    fontSize: 8 * scale,
                  ),
                ),
              ),
            SizedBox(height: 3 * scale),
            Expanded(
              child: GridView.builder(
                padding: EdgeInsets.zero,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _touchKeys.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  crossAxisSpacing: 3,
                  mainAxisSpacing: 3,
                  childAspectRatio: 1.45,
                ),
                itemBuilder: (context, index) {
                  final touche = _touchKeys[index];
                  final estAction = touche == 'OK' || touche == '⌫';
                  return Semantics(
                    button: true,
                    label: touche == 'OK'
                        ? 'Valider le code'
                        : 'Touche $touche',
                    child: Material(
                      color: estAction
                          ? cyanMachine.withValues(alpha: 0.18)
                          : Colors.white.withValues(alpha: 0.08),
                      child: InkWell(
                        key: ValueKey('touche-$touche'),
                        onTap: () => _toucherTouche(touche),
                        child: Center(
                          child: Text(
                            touche,
                            style: TextStyle(
                              color: estAction ? cyanMachine : Colors.white,
                              fontSize: 13 * scale,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _ecranConcept(ConceptObjet concept, double scale) {
    return DecoratedBox(
      decoration: const BoxDecoration(color: Color(0xE9000B0D)),
      child: Padding(
        padding: EdgeInsets.all(9 * scale),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 12 * scale,
              child: texteAjuste(
                'TIROIR ${_etape + 1} OUVERT  /  À TRANSMETTRE ORALEMENT',
                style: TextStyle(
                  color: orangeMachine,
                  fontSize: 9 * scale,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            SizedBox(height: 4 * scale),
            SizedBox(
              height: 24 * scale,
              child: texteAjuste(
                concept.titre,
                style: TextStyle(
                  color: cyanMachine,
                  fontSize: 18 * scale,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            SizedBox(height: 5 * scale),
            Expanded(
              child: SingleChildScrollView(
                child: Text(
                  concept.theorie,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12 * scale,
                    height: 1.25,
                  ),
                ),
              ),
            ),
            if (!_scoreEnvoiReussi && _erreurScore != null)
              SizedBox(
                height: 22 * scale,
                child: texteAjuste(
                  _erreurScore!,
                  textAlign: TextAlign.center,
                  alignment: Alignment.center,
                  style: TextStyle(
                    color: Colors.redAccent,
                    fontSize: 7 * scale,
                  ),
                ),
              ),
            if (_scoreEnvoiTermine && !_scoreEnvoiReussi)
              SizedBox(
                width: double.infinity,
                height: 25 * scale,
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
              height: 34 * scale,
              child: FilledButton(
                key: const ValueKey('concept-transmis'),
                style: FilledButton.styleFrom(
                  backgroundColor: orangeMachine,
                  foregroundColor: Colors.black,
                  padding: EdgeInsets.symmetric(horizontal: 5 * scale),
                ),
                onPressed: _transmettreConcept,
                child: SizedBox(
                  height: 22 * scale,
                  child: texteAjuste(
                    _etape + 1 == _questions.length
                        ? 'NOTION TRANSMISE  /  TERMINER'
                        : 'NOTION TRANSMISE  /  TIROIR SUIVANT',
                    textAlign: TextAlign.center,
                    alignment: Alignment.center,
                    style: TextStyle(
                      fontSize: 9 * scale,
                      fontWeight: FontWeight.bold,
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

  Widget _ecranTermine(double scale) {
    return DecoratedBox(
      decoration: const BoxDecoration(color: Color(0xE9000B0D)),
      child: Padding(
        padding: EdgeInsets.all(10 * scale),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'TOUS LES TIROIRS SONT OUVERTS\nLes cinq notions ont été transmises.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: orangeMachine,
                fontSize: 13 * scale,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 6 * scale),
            Text(
              'ERREURS COMMISES : $_nombreErreurs',
              style: TextStyle(color: Colors.white70, fontSize: 10 * scale),
            ),
            SizedBox(height: 4 * scale),
            Text(
              !_scoreEnvoiTermine
                  ? 'ENVOI DU TEMPS...'
                  : _scoreEnvoiReussi
                  ? 'TEMPS ENREGISTRÉ'
                  : 'TEMPS NON SYNCHRONISÉ',
              style: TextStyle(
                color: _scoreEnvoiReussi ? cyanMachine : Colors.white70,
                fontSize: 9 * scale,
              ),
            ),
            SizedBox(height: 12 * scale),
            SizedBox(
              width: double.infinity,
              height: 30 * scale,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: orangeMachine,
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
