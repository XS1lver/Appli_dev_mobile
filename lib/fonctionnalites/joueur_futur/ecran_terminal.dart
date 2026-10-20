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
    Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => ecranPanneau),
    );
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
              'assets/images/machine_futur_eloignee_v2.png',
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

class _EcranZoomMachine extends StatelessWidget {
  const _EcranZoomMachine();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/machine_futur.png',
            fit: BoxFit.contain,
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
      ),
    );
  }
}