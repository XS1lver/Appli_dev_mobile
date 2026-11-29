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

/// Vue zoomée sur le terminal de la machine du Futur.
///
/// Le joueur y consulte le manuel de démarrage page par page :
/// - La page 1 est ouverte d'office.
/// - Les pages suivantes sont verrouillées : il faut entrer une combinaison
///   de flèches dictée par le joueur du Passé pour les débloquer.
/// - À la dernière page, un bouton permet de passer au Chapitre 2.
class EcranZoomMachine extends ConsumerStatefulWidget {
  const EcranZoomMachine({super.key});

  @override
  ConsumerState<EcranZoomMachine> createState() => _EcranZoomMachineState();
}

class _EcranZoomMachineState extends ConsumerState<EcranZoomMachine> {
  // Dimensions originales de l'image `zoom_superieur.png` en pixels.
  static const double _imageWidth = 821;
  static const double _imageHeight = 1915;

  // Clés de sauvegarde locale dans SharedPreferences (pour reprendre au même endroit).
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

  /// Charge les pages du manuel depuis le serveur puis restaure quelles pages
  /// étaient déjà déverrouillées pour la partie en cours.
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
      // La toute première page (index 0) est toujours accessible.
      pagesDeverrouillees[0] = true;

      // Si l'horodatage correspond à la partie en cours, on restaure la sauvegarde.
      if (debutSauvegarde != null && debutSauvegarde == debutActuel) {
        for (int i = 1; i < donnees.pagesManuel.length; i++) {
          pagesDeverrouillees[i] =
              prefs.getBool('page_deverrouillee_$i') ?? false;
        }
      } else {
        // Sinon c'est une nouvelle partie : on efface l'ancienne sauvegarde.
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

  /// Sauvegarde localement qu'une page vient d'être déverrouillée.
  Future<void> _sauvegarderDeverrouillage(int pageIndex) async {
    final prefs = await SharedPreferences.getInstance();
    final debutActuel = await leaderboardService.chargerDebutPartie();
    await prefs.setInt(_cleDebut, debutActuel);
    await prefs.setBool('page_deverrouillee_$pageIndex', true);
    await prefs.setInt(_clePage, _page);
  }

  /// Enregistre uniquement la page actuellement consultée.
  Future<void> _sauvegarderPageCourante() async {
    final prefs = await SharedPreferences.getInstance();
    final debutActuel = await leaderboardService.chargerDebutPartie();
    await prefs.setInt(_cleDebut, debutActuel);
    await prefs.setInt(_clePage, _page);
  }

  /// Efface toute la progression du manuel dans les préférences locales.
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

  /// Reverrouille toutes les pages (sauf la page 1) via le bouton en haut à droite.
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

  /// Passe à la page précédente (-1) ou suivante (+1) et vide la saisie en cours.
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

  /// Ajoute une flèche tapée par le joueur et vérifie la combinaison auprès du serveur
  /// dès que le nombre attendu de directions est atteint.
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
          // Échelle utilisée pour convertir les coordonnées de l'image source en pixels écran.
          final imageScale = (constraints.maxWidth / _imageWidth).clamp(
            0.0,
            constraints.maxHeight / _imageHeight,
          );

          return Stack(
            fit: StackFit.expand,
            children: [
              Center(
                // Zoom x1.4 pour rapprocher l'écran et les boutons du joueur.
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
                        // Zone du mini-écran de la machine (page déverrouillée ou cadenas).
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
                        // Bouton physique du haut (à gauche de l'écran) : page précédente.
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
                        // Bouton physique du bas (à gauche de l'écran) : page suivante.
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

  /// Construit l'affichage d'une page déjà déverrouillée du manuel.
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

  /// Construit l'écran de cadenas avec le pavé fléché quand la page est verrouillée.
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
