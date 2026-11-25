import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../partage/services/leaderboard_service.dart';
import '../../partage/widgets/chronometre.dart';
import '../../partage/widgets/ecran_crash_transition.dart';
import 'donnees_manuel.dart';
import 'pad_deverrouillage.dart';

class EcranZoomMachine extends StatefulWidget {
  const EcranZoomMachine({super.key});

  @override
  State<EcranZoomMachine> createState() => _EcranZoomMachineState();
}

class _EcranZoomMachineState extends State<EcranZoomMachine> {
  static const double _imageWidth = 821;
  static const double _imageHeight = 1915;
  static const _cleDebut = 'ch1_futur_debut';
  static const _clePage = 'ch1_futur_page';

  int _page = 0;
  late List<bool> _pagesDeverrouillees;
  bool _chargementTermine = false;
  List<String> _saisieEnCours = [];

  @override
  void initState() {
    super.initState();
    _pagesDeverrouillees = List.filled(pagesManuel.length, false);
    _pagesDeverrouillees[0] = true;
    _chargerEtatDeverrouillage();
  }

  Future<void> _chargerEtatDeverrouillage() async {
    final prefs = await SharedPreferences.getInstance();
    final debutSauvegarde = prefs.getInt(_cleDebut);
    final debutActuel = await leaderboardService.chargerDebutPartie();

    if (debutSauvegarde != null && debutSauvegarde == debutActuel) {
      if (!mounted) return;
      setState(() {
        for (int i = 1; i < pagesManuel.length; i++) {
          _pagesDeverrouillees[i] =
              prefs.getBool('page_deverrouillee_$i') ?? false;
        }
        _page = (prefs.getInt(_clePage) ?? 0).clamp(0, pagesManuel.length - 1);
        _chargementTermine = true;
      });
    } else {
      await _effacerSauvegarde(prefs);
      if (!mounted) return;
      setState(() {
        _chargementTermine = true;
      });
    }
  }

  Future<void> _sauvegarderDeverrouillage(int pageIndex) async {
    final prefs = await SharedPreferences.getInstance();
    final debutActuel = await leaderboardService.chargerDebutPartie();
    await prefs.setInt(_cleDebut, debutActuel);
    await prefs.setBool('page_deverrouillee_$pageIndex', true);
    await prefs.setInt(_clePage, _page);
  }

  Future<void> _sauvegarderPageCourante() async {
    final prefs = await SharedPreferences.getInstance();
    final debutActuel = await leaderboardService.chargerDebutPartie();
    await prefs.setInt(_cleDebut, debutActuel);
    await prefs.setInt(_clePage, _page);
  }

  Future<void> _effacerSauvegarde(SharedPreferences prefs) async {
    await prefs.remove(_cleDebut);
    await prefs.remove(_clePage);
    for (int i = 1; i < pagesManuel.length; i++) {
      await prefs.remove('page_deverrouillee_$i');
    }
  }

  Future<void> _reinitialiserManuel() async {
    final prefs = await SharedPreferences.getInstance();
    await _effacerSauvegarde(prefs);
    if (!mounted) return;
    setState(() {
      _pagesDeverrouillees = List.filled(pagesManuel.length, false);
      _pagesDeverrouillees[0] = true;
      _page = 0;
      _saisieEnCours = [];
    });
  }

  void _changerPage(int direction) {
    final nouvellePage =
        (_page + direction).clamp(0, pagesManuel.length - 1);
    setState(() {
      _page = nouvellePage;
      _saisieEnCours = [];
    });
    _sauvegarderPageCourante();
  }

  void _entrerDirection(String direction) {
    if (_page == 0 || _pagesDeverrouillees[_page]) return;

    setState(() {
      _saisieEnCours.add(direction);

      final combinaisonAttendue = combinaisonsPages[_page - 1];

      bool correspondJusquIci = true;
      for (int i = 0; i < _saisieEnCours.length; i++) {
        if (i >= combinaisonAttendue.length ||
            _saisieEnCours[i] != combinaisonAttendue[i]) {
          correspondJusquIci = false;
          break;
        }
      }

      if (!correspondJusquIci) {
        _saisieEnCours = [];
        return;
      }

      if (_saisieEnCours.length == combinaisonAttendue.length) {
        _pagesDeverrouillees[_page] = true;
        _saisieEnCours = [];
        _sauvegarderDeverrouillage(_page);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_chargementTermine) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final bool pageVerrouillee = !_pagesDeverrouillees[_page];

    return Scaffold(
      backgroundColor: Colors.black,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final imageScale = (constraints.maxWidth / _imageWidth).clamp(
            0.0,
            constraints.maxHeight / _imageHeight,
          );

          return Stack(
            fit: StackFit.expand,
            children: [
              Center(
                child: Transform.scale(
                  scale: 1.4,
                  child: SizedBox(
                    width: _imageWidth * imageScale,
                    height: _imageHeight * imageScale,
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
                            padding: EdgeInsets.all(14 * imageScale),
                            child: pageVerrouillee
                                ? _construireEcranVerrouille(imageScale)
                                : _construireContenuPage(imageScale),
                          ),
                        ),
                        Positioned(
                          left: 205 * imageScale,
                          top: 860 * imageScale,
                          width: 75 * imageScale,
                          height: 82 * imageScale,
                          child: Semantics(
                            button: true,
                            label: 'Page précédente du manuel',
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () => _changerPage(-1),
                            ),
                          ),
                        ),
                        Positioned(
                          left: 205 * imageScale,
                          top: 978 * imageScale,
                          width: 75 * imageScale,
                          height: 82 * imageScale,
                          child: Semantics(
                            button: true,
                            label: 'Page suivante du manuel',
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () => _changerPage(1),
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
                  child: IconButton(
                    tooltip: 'Retour',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                  ),
                ),
              ),
              const SafeArea(
                child: Align(
                  alignment: Alignment.topCenter,
                  child: Padding(
                    padding: EdgeInsets.only(top: 12),
                    child: Chronometre(),
                  ),
                ),
              ),
              SafeArea(
                child: Align(
                  alignment: Alignment.topRight,
                  child: IconButton(
                    tooltip: 'Verrouiller à nouveau le manuel',
                    onPressed: _reinitialiserManuel,
                    icon: const Icon(Icons.restart_alt, color: Colors.white),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _construireContenuPage(double imageScale) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'manuel de démarrage',
          maxLines: 1,
          style: TextStyle(
            color: bleuEcranFutur,
            fontSize: 16 * imageScale,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 6 * imageScale),
        Text(
          'PAGE ${_page + 1} / ${pagesManuel.length}',
          style: TextStyle(
            color: bleuEcranFutur.withValues(alpha: 0.75),
            fontSize: 10 * imageScale,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 6 * imageScale),
        Expanded(
          child: SingleChildScrollView(
            child: Text(
              pagesManuel[_page],
              style: TextStyle(
                color: bleuEcranFutur,
                fontSize: 12 * imageScale,
                height: 1.25,
              ),
            ),
          ),
        ),
        // Bouton de transition vers le Chapitre 2 sur la dernière page
        if (_page == pagesManuel.length - 1) ...[
          SizedBox(height: 6 * imageScale),
          SizedBox(
            width: double.infinity,
            height: 26 * imageScale,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Colors.redAccent,
                padding: EdgeInsets.zero,
              ),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const EcranCrashTransition(
                      cheminVideo: 'assets/videos/crash_futur.mp4',
                      routeSuivante: '/chapitre2/futur',
                    ),
                  ),
                );
              },
              child: Text(
                'LANCER LA SYNCHRONISATION',
                style: TextStyle(
                  fontSize: 9 * imageScale,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _construireEcranVerrouille(double imageScale) {
    final combinaisonAttendue = combinaisonsPages[_page - 1];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Text(
          'PAGE ${_page + 1} / ${pagesManuel.length}',
          style: TextStyle(
            color: bleuEcranFutur.withValues(alpha: 0.75),
            fontSize: 10 * imageScale,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 4 * imageScale),
        Icon(
          Icons.lock_outline,
          color: Colors.orangeAccent,
          size: 22 * imageScale,
        ),
        SizedBox(height: 4 * imageScale),
        Text(
          'ACCÈS VERROUILLÉ',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.orangeAccent,
            fontSize: 12 * imageScale,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 4 * imageScale),
        Text(
          'Entrez la combinaison',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: bleuEcranFutur.withValues(alpha: 0.6),
            fontSize: 9 * imageScale,
          ),
        ),
        SizedBox(height: 6 * imageScale),
        Expanded(
          child: PadDeverrouillage(
            longueurCombinaison: combinaisonAttendue.length,
            saisieEnCours: _saisieEnCours,
            onDirection: _entrerDirection,
            imageScale: imageScale,
          ),
        ),
      ],
    );
  }
}