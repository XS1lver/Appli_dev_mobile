import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../partage/services/audio_service.dart';
import '../constantes_chapitre2.dart';
import '../modeles/scenario_objet.dart';

/// Deuxième phase d'une étape côté Futur : affiche le module à configurer,
/// la consigne et la liste des réponses cliquables (QCM).
class PanneauConfigurationFutur extends ConsumerWidget {
  final ConceptObjet concept;
  final String? message;
  final bool verificationEnCours;
  final double scale;
  final ValueChanged<String> onConfigurer;

  const PanneauConfigurationFutur({
    super.key,
    required this.concept,
    required this.message,
    required this.verificationEnCours,
    required this.scale,
    required this.onConfigurer,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
                'CONFIGURER  /  ${concept.objet}',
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
                          onTap: verificationEnCours
                              ? null
                              : () {
                                  ref.read(audioServiceProvider).jouerBouton();
                                  onConfigurer(choix);
                                },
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
            if (message != null)
              SizedBox(
                height: 11 * scale,
                child: texteAjuste(
                  message!,
                  style: TextStyle(
                    color: message!.contains('incorrecte')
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
}
