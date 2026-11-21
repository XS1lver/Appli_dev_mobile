import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'donnees_manuel.dart';
import 'pad_deverrouillage.dart';

/// Écran zoomé sur la machine du futur.
///
/// Affiche le manuel page par page. Chaque page (sauf la première) est
/// verrouillée tant que le joueur n'a pas entré la bonne combinaison
/// directionnelle. Une fois déverrouillée, la page le reste définitivement
/// grâce à [SharedPreferences].
class EcranZoomMachine extends StatefulWidget {
  const EcranZoomMachine({super.key});

  @override
  State<EcranZoomMachine> createState() => _EcranZoomMachineState();
}

class _EcranZoomMachineState extends State<EcranZoomMachine> {
  static const double _imageWidth = 821;
  static const double _imageHeight = 1915;

  int _page = 0;
  late List<bool> _pagesDeverrouillees;
  bool _chargementTermine = false;
  List<String> _saisieEnCours = [];

  // ---------------------------------------------------------------------------
  // Cycle de vie
  // ---------------------------------------------------------------------------

  @override
  void initState() {
    super.initState();
    _pagesDeverrouillees = List.filled(pagesManuel.length, false);
    _pagesDeverrouillees[0] = true; // La page 1 est toujours accessible
    _chargerEtatDeverrouillage();
  }

  // ---------------------------------------------------------------------------
  // Persistance
  // ---------------------------------------------------------------------------

  Future<void> _chargerEtatDeverrouillage() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      for (int i = 1; i < pagesManuel.length; i++) {
        _pagesDeverrouillees[i] =
            prefs.getBool('page_deverrouillee_$i') ?? false;
      }
      _chargementTermine = true;
    });
  }

  Future<void> _sauvegarderDeverrouillage(int pageIndex) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('page_deverrouillee_$pageIndex', true);
  }

  // ---------------------------------------------------------------------------
  // Navigation entre pages
  // ---------------------------------------------------------------------------

  void _changerPage(int direction) {
    final nouvellePage =
        (_page + direction).clamp(0, pagesManuel.length - 1);
    setState(() {
      _page = nouvellePage;
      _saisieEnCours = [];
    });
  }

  // ---------------------------------------------------------------------------
  // Logique de déverrouillage
  // ---------------------------------------------------------------------------

  void _entrerDirection(String direction) {
    if (_page == 0 || _pagesDeverrouillees[_page]) return;

    setState(() {
      _saisieEnCours.add(direction);

      final combinaisonAttendue = combinaisonsPages[_page - 1];

      // Vérifier si la saisie correspond au début de la combinaison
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

      // Combinaison complète et correcte
      if (_saisieEnCours.length == combinaisonAttendue.length) {
        _pagesDeverrouillees[_page] = true;
        _saisieEnCours = [];
        _sauvegarderDeverrouillage(_page);
      }
    });
  }

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------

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
                        // Zone d'affichage de l'écran du manuel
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
                        // Bouton page précédente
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
                        // Bouton page suivante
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
            ],
          );
        },
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Sous-widgets du contenu de l'écran
  // ---------------------------------------------------------------------------

  /// Contenu normal de la page (déverrouillée).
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
        SizedBox(height: 10 * imageScale),
        Text(
          'PAGE ${_page + 1} / ${pagesManuel.length}',
          style: TextStyle(
            color: bleuEcranFutur.withValues(alpha: 0.75),
            fontSize: 10 * imageScale,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 8 * imageScale),
        Expanded(
          child: Text(
            pagesManuel[_page],
            style: TextStyle(
              color: bleuEcranFutur,
              fontSize: 13 * imageScale,
              height: 1.25,
            ),
          ),
        ),
      ],
    );
  }

  /// Écran de verrouillage avec le pad directionnel.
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
