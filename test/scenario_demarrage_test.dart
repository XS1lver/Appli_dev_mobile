import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:appli_dev_mobile/partage/modeles/scenario_demarrage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ScenarioDemarrageNotifier', () {
    late ProviderContainer container;

    setUp(() {
      container = ProviderContainer();
    });

    tearDown(() {
      container.dispose();
    });

    test('Etat initial correct et clé initiale pour le futur fournie', () {
      final state = container.read(scenarioDemarrageProvider);
      expect(state.etape, 0);
      expect(state.code, 'ERR-00');
      expect(state.nombreErreurs, 0);
      expect(state.codeDeverrouillage, '↑ ↑ ↓'); // Déverrouille la page 2
      expect(state.boutonsActifs.every((b) => !b), true);
    });

    test('Progression complète de la séquence', () {
      final notifier = container.read(scenarioDemarrageProvider.notifier);

      // Étape 1 : Bouton 0 (Alimentation 1)
      notifier.manipulerBouton(0);
      var state = container.read(scenarioDemarrageProvider);
      expect(state.etape, 1);
      expect(state.code, 'PWR-01');
      expect(state.codeDeverrouillage, '↑ ↑ ↓');

      // Étape 2 : Bouton 1 (Alimentation 2) -> Alimentation complète
      notifier.manipulerBouton(1);
      state = container.read(scenarioDemarrageProvider);
      expect(state.etape, 2);
      expect(state.code, 'PWR-02');
      expect(state.codeDeverrouillage, '← → ←'); // Déverrouille page 3

      // Étape 3 : Bouton 16 (Molette 1)
      notifier.manipulerBouton(16);
      state = container.read(scenarioDemarrageProvider);
      expect(state.etape, 3);
      expect(state.code, 'CAL-01');
      expect(state.codeDeverrouillage, '← → ←');

      // Étape 4 : Bouton 18 (Molette 3) -> Calibration complète
      notifier.manipulerBouton(18);
      state = container.read(scenarioDemarrageProvider);
      expect(state.etape, 4);
      expect(state.code, 'CAL-OK');
      expect(state.codeDeverrouillage, '↓ ↑ ↓'); // Déverrouille page 4

      // Étape 5 : Bouton 28 (Clavier 1)
      notifier.manipulerBouton(28);
      state = container.read(scenarioDemarrageProvider);
      expect(state.etape, 5);
      expect(state.code, 'KEY-01');
      expect(state.codeDeverrouillage, '↓ ↑ ↓');

      // Étape 6 : Bouton 32 (Clavier 5) -> Validation complète
      notifier.manipulerBouton(32);
      state = container.read(scenarioDemarrageProvider);
      expect(state.etape, 6);
      expect(state.code, 'M-04 OK');
      expect(state.codeDeverrouillage, '→ → ↑'); // Déverrouille page 5
    });

    test('Erreur réinitialise à l étape 0 et restaure la clé initiale', () {
      final notifier = container.read(scenarioDemarrageProvider.notifier);

      // Étape 1 valide
      notifier.manipulerBouton(0);
      expect(container.read(scenarioDemarrageProvider).etape, 1);

      // Mauvais bouton (ex: bouton 5)
      notifier.manipulerBouton(5);
      final state = container.read(scenarioDemarrageProvider);
      expect(state.etape, 0);
      expect(state.code, 'ERR-01');
      expect(state.nombreErreurs, 1);
      expect(state.codeDeverrouillage, '↑ ↑ ↓');
      expect(state.boutonsActifs.every((b) => !b), true);
    });

    test('Désactiver un bouton ne perd pas la clé de déverrouillage', () {
      final notifier = container.read(scenarioDemarrageProvider.notifier);

      // Activer bouton 0
      notifier.manipulerBouton(0);
      expect(container.read(scenarioDemarrageProvider).codeDeverrouillage, '↑ ↑ ↓');

      // Relâcher bouton 0
      notifier.manipulerBouton(0);
      final state = container.read(scenarioDemarrageProvider);
      expect(state.boutonsActifs[0], false);
      expect(state.codeDeverrouillage, '↑ ↑ ↓');
    });
  });
}
