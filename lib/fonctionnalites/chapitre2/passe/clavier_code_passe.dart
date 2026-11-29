import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../partage/services/audio_service.dart';
import '../constantes_chapitre2.dart';

/// Clavier à 16 touches affiché dans l'écran du Passé pour saisir le code
/// dicté par le joueur du Futur (ex: `OBJ-101`).
class ClavierCodePasse extends ConsumerWidget {
  // Disposition fixe des 16 touches en grille 4x4.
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

  final int etape;
  final int totalEtapes;
  final int nombreErreurs;
  final String saisie;
  final String? messageErreur;
  final double scale;
  final ValueChanged<String> onTouche;

  const ClavierCodePasse({
    super.key,
    required this.etape,
    required this.totalEtapes,
    required this.nombreErreurs,
    required this.saisie,
    required this.messageErreur,
    required this.scale,
    required this.onTouche,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
                    'TIROIR ${etape + 1} / $totalEtapes',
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
                    'ERREURS $nombreErreurs',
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
              saisie.isEmpty ? '_ _ _ - _ _ _' : saisie,
              key: const ValueKey('code-saisi'),
              maxLines: 1,
              style: TextStyle(
                color: messageErreur == null ? cyanMachine : Colors.redAccent,
                fontSize: 19 * scale,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5 * scale,
              ),
            ),
            if (messageErreur != null)
              SizedBox(
                height: 12 * scale,
                child: texteAjuste(
                  messageErreur!,
                  style: TextStyle(
                    color: Colors.redAccent,
                    fontSize: 8 * scale,
                  ),
                ),
              ),
            SizedBox(height: 3 * scale),
            // Grille 4 colonnes x 4 lignes de touches cliquables.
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
                        onTap: () {
                          ref.read(audioServiceProvider).jouerBouton();
                          onTouche(touche);
                        },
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
}
