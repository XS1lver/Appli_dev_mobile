import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../partage/modeles/scenario_objet.dart';
import '../../partage/services/leaderboard_service.dart';

const _cyanMachine = Color(0xFF55E7F5);
const _orangeMachine = Color(0xFFFFA849);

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

  int _etape = 0;
  int _nombreErreurs = 0;
  bool _tiroirOuvert = false;
  bool _scoreEnvoiTermine = false;
  bool _scoreEnvoiReussi = false;
  String? _erreurScore;
  String _saisie = '';
  String? _messageErreur;

  void _toucherTouche(String touche) {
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
      } else if (_saisie.toUpperCase() == conceptsObjet[_etape].code) {
        setState(() {
          _tiroirOuvert = true;
          _messageErreur = null;
          _saisie = '';
        });
      } else {
        setState(() {
          _nombreErreurs++;
          _messageErreur = 'Code refusé. Vérifiez le code dicté.';
          _saisie = '';
        });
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
    final partieTerminee = _etape + 1 >= conceptsObjet.length;
    setState(() {
      _tiroirOuvert = false;
      _messageErreur = null;
      if (_etape < conceptsObjet.length) _etape++;
    });
    if (partieTerminee) await _synchroniserScore();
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

  void _reinitialiser() {
    setState(() {
      _etape = 0;
      _nombreErreurs = 0;
      _tiroirOuvert = false;
      _saisie = '';
      _messageErreur = null;
      _scoreEnvoiTermine = false;
      _scoreEnvoiReussi = false;
      _erreurScore = null;
    });
    leaderboardService.demarrerPartie();
  }

  @override
  Widget build(BuildContext context) {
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
                            child: _etape >= conceptsObjet.length
                                ? _ecranTermine(uiScale)
                                : _tiroirOuvert
                                ? _ecranConcept(conceptsObjet[_etape], uiScale)
                                : _ecranSaisie(uiScale),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SafeArea(
                child: Align(
                  alignment: Alignment.topLeft,
                  child: _machineAction(
                    tooltip: 'Retour au menu',
                    icone: Icons.arrow_back,
                    onPressed:
                        _etape >= conceptsObjet.length && !_scoreEnvoiTermine
                        ? null
                        : () => context.go('/'),
                  ),
                ),
              ),
              SafeArea(
                child: Align(
                  alignment: Alignment.topRight,
                  child: _machineAction(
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

  Widget _ecranSaisie(double scale) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xE9000B0D),
        border: Border.all(color: _cyanMachine.withValues(alpha: 0.55)),
      ),
      child: Padding(
        padding: EdgeInsets.all(5 * scale),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: _texteAjuste(
                    'TIROIR ${_etape + 1} / ${conceptsObjet.length}',
                    style: TextStyle(
                      color: _cyanMachine,
                      fontSize: 10 * scale,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                SizedBox(width: 4 * scale),
                SizedBox(
                  width: 58 * scale,
                  child: _texteAjuste(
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
                color: _messageErreur == null ? _cyanMachine : Colors.redAccent,
                fontSize: 19 * scale,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5 * scale,
              ),
            ),
            if (_messageErreur != null)
              SizedBox(
                height: 12 * scale,
                child: _texteAjuste(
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
                          ? _cyanMachine.withValues(alpha: 0.18)
                          : Colors.white.withValues(alpha: 0.08),
                      child: InkWell(
                        key: ValueKey('touche-$touche'),
                        onTap: () => _toucherTouche(touche),
                        child: Center(
                          child: Text(
                            touche,
                            style: TextStyle(
                              color: estAction ? _cyanMachine : Colors.white,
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
              child: _texteAjuste(
                'TIROIR ${_etape + 1} OUVERT  /  À TRANSMETTRE ORALEMENT',
                style: TextStyle(
                  color: _orangeMachine,
                  fontSize: 9 * scale,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            SizedBox(height: 4 * scale),
            SizedBox(
              height: 24 * scale,
              child: _texteAjuste(
                concept.titre,
                style: TextStyle(
                  color: _cyanMachine,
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
                child: _texteAjuste(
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
                  backgroundColor: _orangeMachine,
                  foregroundColor: Colors.black,
                  padding: EdgeInsets.symmetric(horizontal: 5 * scale),
                ),
                onPressed: _transmettreConcept,
                child: SizedBox(
                  height: 22 * scale,
                  child: _texteAjuste(
                    _etape + 1 == conceptsObjet.length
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
                color: _orangeMachine,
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
                color: _scoreEnvoiReussi ? _cyanMachine : Colors.white70,
                fontSize: 9 * scale,
              ),
            ),
            SizedBox(height: 12 * scale),
            SizedBox(
              width: double.infinity,
              height: 30 * scale,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: _orangeMachine,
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

class EcranChapitre2Futur extends StatefulWidget {
  const EcranChapitre2Futur({super.key});

  @override
  State<EcranChapitre2Futur> createState() => _EcranChapitre2FuturState();
}

class _EcranChapitre2FuturState extends State<EcranChapitre2Futur> {
  static const double _imageWidth = 821;
  static const double _imageHeight = 1915;
  static const double _zoom = 1.7;

  int _etape = 0;
  int _nombreErreurs = 0;
  bool _notionRecue = false;
  bool _scoreEnvoiTermine = false;
  bool _scoreEnvoiReussi = false;
  String? _erreurScore;
  String? _message;

  Future<void> _configurer(String choix) async {
    final concept = conceptsObjet[_etape];
    if (choix == concept.solution) {
      final partieTerminee = _etape + 1 >= conceptsObjet.length;
      setState(() {
        _etape++;
        _notionRecue = false;
        _message = 'Boîte configurée. Dictez le prochain code au Passé.';
      });
      if (partieTerminee) await _synchroniserScore();
    } else {
      setState(() {
        _nombreErreurs++;
        _message = 'Configuration incorrecte. Écoutez à nouveau le Passé.';
      });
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

  void _reinitialiser() {
    setState(() {
      _etape = 0;
      _nombreErreurs = 0;
      _notionRecue = false;
      _message = null;
      _scoreEnvoiTermine = false;
      _scoreEnvoiReussi = false;
      _erreurScore = null;
    });
    leaderboardService.demarrerPartie();
  }

  @override
  Widget build(BuildContext context) {
    final termine = _etape >= conceptsObjet.length;
    final concept = termine ? null : conceptsObjet[_etape];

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
              SafeArea(
                child: Align(
                  alignment: Alignment.topLeft,
                  child: _machineAction(
                    tooltip: 'Retour au menu',
                    icone: Icons.arrow_back,
                    onPressed: termine && !_scoreEnvoiTermine
                        ? null
                        : () => context.go('/'),
                  ),
                ),
              ),
              SafeArea(
                child: Align(
                  alignment: Alignment.topRight,
                  child: _machineAction(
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
                  color: _cyanMachine,
                  fontSize: 10 * scale,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Center(
                child: Text(
                  concept!.code,
                  key: const ValueKey('code-a-dicter'),
                  style: TextStyle(
                    color: _cyanMachine,
                    fontSize: 22 * scale,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
              Text(
                'BOÎTE ${_etape + 1} / ${conceptsObjet.length}  •  ERREURS $_nombreErreurs',
                style: TextStyle(color: Colors.white70, fontSize: 8 * scale),
              ),
              SizedBox(
                width: double.infinity,
                height: 25 * scale,
                child: Material(
                  color: _cyanMachine,
                  child: InkWell(
                    key: const ValueKey('notion-recue'),
                    onTap: () => setState(() {
                      _notionRecue = true;
                      _message = null;
                    }),
                    child: Center(
                      child: Text(
                        'J’AI REÇU LA NOTION DU PASSÉ',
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
              child: _texteAjuste(
                'CONFIGURER  /  ${concept!.objet}',
                style: TextStyle(
                  color: _orangeMachine,
                  fontSize: 10 * scale,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            SizedBox(height: 2 * scale),
            SizedBox(
              height: 25 * scale,
              child: _texteAjuste(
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
                          onTap: () => _configurer(choix),
                          child: Container(
                            width: double.infinity,
                            alignment: Alignment.centerLeft,
                            padding: EdgeInsets.symmetric(
                              horizontal: 5 * scale,
                            ),
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: _cyanMachine.withValues(alpha: 0.4),
                              ),
                            ),
                            child: Padding(
                              padding: EdgeInsets.all(2 * scale),
                              child: _texteAjuste(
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
                child: _texteAjuste(
                  _message!,
                  style: TextStyle(
                    color: _message!.contains('incorrecte')
                        ? Colors.redAccent
                        : _cyanMachine,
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
            _texteAjuste(
              titre,
              textAlign: TextAlign.center,
              alignment: Alignment.center,
              style: TextStyle(
                color: couleur,
                fontSize: 10 * scale,
                fontWeight: FontWeight.bold,
              ),
            ),
            _texteAjuste(
              '$contenu\nErreurs : $_nombreErreurs',
              textAlign: TextAlign.center,
              alignment: Alignment.center,
              style: TextStyle(
                color: couleur,
                fontSize: 13 * scale,
                fontWeight: FontWeight.bold,
              ),
            ),
            _texteAjuste(
              !_scoreEnvoiTermine
                  ? 'ENVOI DU TEMPS...'
                  : _scoreEnvoiReussi
                  ? 'TEMPS ENREGISTRÉ'
                  : 'TEMPS NON SYNCHRONISÉ',
              textAlign: TextAlign.center,
              alignment: Alignment.center,
              style: TextStyle(
                color: _scoreEnvoiReussi ? _cyanMachine : Colors.white70,
                fontSize: 9 * scale,
              ),
            ),
            if (!_scoreEnvoiReussi && _erreurScore != null)
              _texteAjuste(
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

Widget _texteAjuste(
  String texte, {
  required TextStyle style,
  TextAlign textAlign = TextAlign.left,
  Alignment alignment = Alignment.centerLeft,
}) {
  return LayoutBuilder(
    builder: (context, constraints) => FittedBox(
      fit: BoxFit.scaleDown,
      alignment: alignment,
      child: SizedBox(
        width: constraints.maxWidth,
        child: Text(texte, textAlign: textAlign, style: style),
      ),
    ),
  );
}

Widget _machineAction({
  required String tooltip,
  required IconData icone,
  required VoidCallback? onPressed,
}) {
  return Padding(
    padding: const EdgeInsets.all(8),
    child: Material(
      color: Colors.black.withValues(alpha: 0.6),
      shape: const CircleBorder(),
      child: IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        color: Colors.white,
        icon: Icon(icone),
      ),
    ),
  );
}
