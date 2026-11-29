import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../modeles/scenario_chapitre1.dart';
import '../services/chapitre1_service.dart';
import '../../../noyau/theme/couleurs_epoques.dart';
import '../../../partage/services/audio_service.dart';
import '../../../partage/services/leaderboard_service.dart';
import '../../../partage/widgets/chronometre.dart';
import '../../../partage/widgets/ecran_crash_transition.dart';
import 'donnees_manuel.dart';
import 'pad_deverrouillage.dart';

class EcranZoomMachine extends ConsumerStatefulWidget {
  const EcranZoomMachine({super.key});

  @override
  ConsumerState<EcranZoomMachine> createState() => _EcranZoomMachineState();
}

class _EcranZoomMachineState extends ConsumerState<EcranZoomMachine> {
  static const double _imageWidth = 821;
  static const double _imageHeight = 1915;
  static const _cleDebut = 'ch1_futur_debut';
  static const _clePage = 'ch1_futur_page';

  int _page = 0;
  List<bool> _pagesDeverrouillees = [];
  bool _chargementTermine = false;
  bool _verificationEnCours = false;
  String? _erreurChargement;
  String? _messageCombinaison;
  ScenarioChapitre1? _donnees;
  List<String> _saisieEnCours = [];

  @override
  void initState() {
    super.initState();
    _chargerEtatDeverrouillage();
  }

  Future<void> _chargerEtatDeverrouillage() async {
    try {
      final donnees = await chapitre1Service.charger();
      final prefs = await SharedPreferences.getInstance();
      final debutSauvegarde = prefs.getInt(_cleDebut);
      final debutActuel = await leaderboardService.chargerDebutPartie();
      final pagesDeverrouillees = List.filled(
        donnees.pagesManuel.length,
        false,
      );
      pagesDeverrouillees[0] = true;

      if (debutSauvegarde != null && debutSauvegarde == debutActuel) {
        for (int i = 1; i < donnees.pagesManuel.length; i++) {
          pagesDeverrouillees[i] =
              prefs.getBool('page_deverrouillee_$i') ?? false;
        }
      } else {
        await _effacerSauvegarde(prefs, donnees.pagesManuel.length);
      }

      if (!mounted) return;
      setState(() {
        _donnees = donnees;
        _pagesDeverrouillees = pagesDeverrouillees;
        _page = (prefs.getInt(_clePage) ?? 0).clamp(
          0,
          donnees.pagesManuel.length - 1,
        );
        _chargementTermine = true;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _erreurChargement = error.toString();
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

  Future<void> _effacerSauvegarde(
    SharedPreferences prefs,
    int nombrePages,
  ) async {
    await prefs.remove(_cleDebut);
    await prefs.remove(_clePage);
    for (int i = 1; i < nombrePages; i++) {
      await prefs.remove('page_deverrouillee_$i');
    }
  }

  Future<void> _reinitialiserManuel() async {
    final prefs = await SharedPreferences.getInstance();
    await _effacerSauvegarde(prefs, _donnees!.pagesManuel.length);
    if (!mounted) return;
    setState(() {
      _pagesDeverrouillees = List.filled(_donnees!.pagesManuel.length, false);
      _pagesDeverrouillees[0] = true;
      _page = 0;
      _saisieEnCours = [];
    });
  }

  void _changerPage(int direction) {
    ref.read(audioServiceProvider).jouerBouton();
    final nouvellePage = (_page + direction).clamp(
      0,
      _donnees!.pagesManuel.length - 1,
    );
    setState(() {
      _page = nouvellePage;
      _saisieEnCours = [];
    });
    _sauvegarderPageCourante();
  }

  Future<void> _entrerDirection(String direction) async {
    if (_page == 0 || _pagesDeverrouillees[_page] || _verificationEnCours) {
      return;
    }

    final saisie = [..._saisieEnCours, direction];
    final longueurAttendue = _donnees!.combinaisonsPages[_page - 1].length;
    if (saisie.length < longueurAttendue) {
      setState(() {
        _saisieEnCours = saisie;
        _messageCombinaison = null;
      });
      return;
    }

    setState(() {
      _saisieEnCours = saisie;
      _verificationEnCours = true;
      _messageCombinaison = null;
    });
    var correct = false;
    try {
      correct = await chapitre1Service.verifierCombinaison(
        page: _page,
        combinaison: saisie,
      );
    } catch (_) {
      if (mounted) {
        setState(() {
          _saisieEnCours = [];
          _messageCombinaison =
              'Combinaison non vérifiée. Serveur indisponible.';
        });
      }
      return;
    } finally {
      if (mounted) setState(() => _verificationEnCours = false);
    }

    if (!mounted) return;
    setState(() {
      _saisieEnCours = [];
      if (correct) {
        _pagesDeverrouillees[_page] = true;
      } else {
        _messageCombinaison = 'Combinaison incorrecte.';
      }
    });
    if (correct) _sauvegarderDeverrouillage(_page);
  }

  @override
  Widget build(BuildContext context) {
    if (!_chargementTermine) {
      return const Scaffold(
        backgroundColor: fondEcranFutur,
        body: Center(child: CircularProgressIndicator()),
      );
    }
    if (_erreurChargement != null) {
      return Scaffold(
        backgroundColor: fondEcranFutur,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Manuel indisponible\n$_erreurChargement',
                textAlign: TextAlign.center,
                style: const TextStyle(color: texteSurFondEpoque),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () {
                  ref.read(audioServiceProvider).jouerBouton();
                  setState(() {
                    _chargementTermine = false;
                    _erreurChargement = null;
                  });
                  _chargerEtatDeverrouillage();
                },
                icon: const Icon(Icons.refresh),
                label: const Text('Réessayer'),
              ),
            ],
          ),
        ),
      );
    }

    final bool pageVerrouillee = !_pagesDeverrouillees[_page];

    return Scaffold(
      backgroundColor: fondEcranFutur,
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
                  child: boutonActionEcran(
                    tooltip: 'Retour',
                    icone: Icons.arrow_back,
                    onPressed: () {
                      ref.read(audioServiceProvider).jouerBouton();
                      Navigator.of(context).pop();
                    },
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
                  child: boutonActionEcran(
                    tooltip: 'Verrouiller à nouveau le manuel',
                    icone: Icons.restart_alt,
                    onPressed: () {
                      ref.read(audioServiceProvider).jouerBouton();
                      _reinitialiserManuel();
                    },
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
          'PAGE ${_page + 1} / ${_donnees!.pagesManuel.length}',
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
              _donnees!.pagesManuel[_page],
              style: TextStyle(
                color: bleuEcranFutur,
                fontSize: 12 * imageScale,
                height: 1.25,
              ),
            ),
          ),
        ),
        // Bouton de transition vers le Chapitre 2 sur la dernière page
        if (_page == _donnees!.pagesManuel.length - 1) ...[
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
                ref.read(audioServiceProvider).jouerBouton();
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
    final longueurCombinaison = _donnees!.combinaisonsPages[_page - 1].length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Text(
          'PAGE ${_page + 1} / ${_donnees!.pagesManuel.length}',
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
          _messageCombinaison ?? 'Entrez la combinaison',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: bleuEcranFutur.withValues(alpha: 0.6),
            fontSize: 9 * imageScale,
          ),
        ),
        SizedBox(height: 6 * imageScale),
        Expanded(
          child: PadDeverrouillage(
            longueurCombinaison: longueurCombinaison,
            saisieEnCours: _saisieEnCours,
            onDirection: _entrerDirection,
            imageScale: imageScale,
          ),
        ),
      ],
    );
  }
}
