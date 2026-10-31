import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class EcranMachineFutur extends ConsumerStatefulWidget {
  const EcranMachineFutur({super.key});

  @override
  ConsumerState<EcranMachineFutur> createState() => _EcranMachineFuturState();
}

class _EcranMachineFuturState extends ConsumerState<EcranMachineFutur> {
  // État local pour savoir si un bouton spécifique est activé

  void _zoomerSurPanneau(Widget ecranPanneau) {
    // Utilisation du Navigator classique pour avoir un bouton "Retour" natif
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (context) => ecranPanneau));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: LayoutBuilder(
        builder: (context, constraints) => Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              'assets/images/futur/machine_futur_eloignee_v2.png',
              fit: BoxFit.fill,
            ),
            Positioned(
              left: constraints.maxWidth * 0.28,
              top: constraints.maxHeight * 0.31,
              width: constraints.maxWidth * 0.44,
              height: constraints.maxHeight * 0.35,
              child: Semantics(
                button: true,
                label: 'Zoomer sur la machine',
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _zoomerSurPanneau(const _EcranZoomMachine()),
                  child: const SizedBox.expand(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EcranZoomMachine extends StatefulWidget {
  const _EcranZoomMachine();

  @override
  State<_EcranZoomMachine> createState() => _EcranZoomMachineState();
}

class _EcranZoomMachineState extends State<_EcranZoomMachine> {
  static const double _imageWidth = 821;
  static const double _imageHeight = 1915;
  static const Color _bleuEcran = Color(0xFF35D8F2);

  static const List<String> _pages = [
    'UNITÉ M-04 — MANUEL DE SERVICE\nProcédure locale de remise en route.',
    '01 — ALIMENTATION\nSur le bord supérieur du panneau inférieur, activez les deux commandes de gauche à droite. L’écran de diagnostic est sur le panneau supérieur.',
    '02 — CALIBRATION\nDans le bloc des six boutons carrés à gauche, activez la première puis la troisième molette de la rangée du haut.',
    '03 — VALIDATION\nSur le clavier rectangulaire en bas à droite, activez la première puis la dernière touche de la rangée supérieure.',
    'FIN DE PROCÉDURE\nLe code M-04 OK confirme le démarrage. Toute commande inattendue remet les commandes au repos : recommencez à la page 02.',
  ];

  int _page = 0;

  void _changerPage(int direction) {
    setState(() {
      _page = (_page + direction).clamp(0, _pages.length - 1);
    });
  }

  @override
  Widget build(BuildContext context) {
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
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'manuel de démarrage',
                                  maxLines: 1,
                                  style: TextStyle(
                                    color: _bleuEcran,
                                    fontSize: 16 * imageScale,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                SizedBox(height: 10 * imageScale),
                                Text(
                                  'PAGE ${_page + 1} / ${_pages.length}',
                                  style: TextStyle(
                                    color: _bleuEcran.withValues(alpha: 0.75),
                                    fontSize: 10 * imageScale,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                SizedBox(height: 8 * imageScale),
                                Expanded(
                                  child: Text(
                                    _pages[_page],
                                    style: TextStyle(
                                      color: _bleuEcran,
                                      fontSize: 13 * imageScale,
                                      height: 1.25,
                                    ),
                                  ),
                                ),
                              ],
                            ),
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
            ],
          );
        },
      ),
    );
  }
}
