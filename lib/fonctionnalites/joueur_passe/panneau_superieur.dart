import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../partage/modeles/scenario_demarrage.dart';

class PanneauSuperieur extends ConsumerStatefulWidget {
  const PanneauSuperieur({super.key});

  @override
  ConsumerState<PanneauSuperieur> createState() => _PanneauSuperieurState();
}

class _PanneauSuperieurState extends ConsumerState<PanneauSuperieur> {
  @override
  Widget build(BuildContext context) {
    final scenario = ref.watch(scenarioDemarrageProvider);

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      extendBodyBehindAppBar: true, // L'image passe sous l'AppBar
      body: LayoutBuilder(
        builder: (context, contraintes) {
          return Center(
            child: Stack(
              children: [
                Image.asset(
                  'assets/images/passe/machine_passe_zoom_haut_v2.png',
                  fit: BoxFit.contain,
                ),
                Positioned.fill(
                  child: LayoutBuilder(
                    builder: (context, imageContraintes) {
                      final largeurImage = imageContraintes.maxWidth;
                      final hauteurImage = imageContraintes.maxHeight;
                      final echelle = largeurImage / 941;

                      return Stack(
                        fit: StackFit.expand,
                        children: [
                          Positioned(
                            left: largeurImage * 0.15,
                            top: hauteurImage * 0.35,
                            width: largeurImage * 0.515,
                            height: hauteurImage * 0.265,
                            child: Padding(
                              padding: EdgeInsets.all(14 * echelle),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'DIAGNOSTIC M-04',
                                    maxLines: 1,
                                    style: TextStyle(
                                      color: const Color(0xFF35D8F2),
                                      fontSize: 25 * echelle,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  SizedBox(height: 8 * echelle),
                                  Text(
                                    scenario.code,
                                    maxLines: 1,
                                    style: TextStyle(
                                      color: scenario.code.startsWith('ERR-')
                                          ? Colors.redAccent
                                          : const Color(0xFF35D8F2),
                                      fontSize: 31 * echelle,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  SizedBox(height: 6 * echelle),
                                  Expanded(
                                    child: Text(
                                      scenario.message,
                                      maxLines: 3,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: const Color(0xFF35D8F2),
                                        fontSize: 23 * echelle,
                                        height: 1.15,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    '${scenario.etape}/6  •  ERREURS ${scenario.nombreErreurs}',
                                    maxLines: 1,
                                    style: TextStyle(
                                      color: const Color(0xFF35D8F2)
                                          .withValues(alpha: 0.75),
                                      fontSize: 18 * echelle,
                                    ),
                                  ),
                                  if (scenario.codeDeverrouillage != null)
                                    Text(
                                      'CLÉ: ${scenario.codeDeverrouillage}',
                                      maxLines: 1,
                                      style: TextStyle(
                                        color: Colors.greenAccent,
                                        fontSize: 18 * echelle,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  if (scenario.codeDeverrouillage == null)
                                    Text(
                                      scenario.dernierEvenement,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: const Color(0xFF35D8F2)
                                            .withValues(alpha: 0.75),
                                        fontSize: 15 * echelle,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
