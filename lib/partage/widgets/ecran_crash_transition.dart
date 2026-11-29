import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:video_player/video_player.dart';

import '../services/audio_service.dart';

/// Écran de transition joué entre le Chapitre 1 et le Chapitre 2.
///
/// Met temporairement la musique de fond en pause, lance la vidéo de crash
/// ([cheminVideo]), puis bascule automatiquement vers [routeSuivante].
class EcranCrashTransition extends ConsumerStatefulWidget {
  final String cheminVideo;
  final String routeSuivante;

  const EcranCrashTransition({
    super.key,
    required this.cheminVideo,
    required this.routeSuivante,
  });

  @override
  ConsumerState<EcranCrashTransition> createState() =>
      _EcranCrashTransitionState();
}

class _EcranCrashTransitionState extends ConsumerState<EcranCrashTransition> {
  late final VideoPlayerController _controller;
  bool _navigationLancee = false;
  bool _ambianceMiseEnPause = false;

  @override
  void initState() {
    super.initState();
    _initialiserVideo();
  }

  /// Charge la vidéo, coupe la musique pendant la lecture et démarre la vidéo.
  Future<void> _initialiserVideo() async {
    _controller = VideoPlayerController.asset(widget.cheminVideo);
    try {
      await _controller.initialize();
      if (!mounted) return;

      await ref.read(audioServiceProvider).mettreEnPause();
      _ambianceMiseEnPause = true;

      HapticFeedback.heavyImpact();
      _controller.addListener(_surveillerFinLecture);
      setState(() {});
      await _controller.play();
    } catch (_) {
      // Filet de sécurité : si la vidéo ne peut pas être lue, on passe quand même au Chapitre 2.
      _allerAuChapitre2();
    }
  }

  /// Vérifie en continu si la vidéo vient d'arriver à la fin.
  void _surveillerFinLecture() {
    if (_navigationLancee || !_controller.value.isInitialized) return;
    final position = _controller.value.position;
    final duree = _controller.value.duration;

    if (duree > Duration.zero && position >= duree) {
      _allerAuChapitre2();
    }
  }

  /// Relance la musique de fond et navigue vers l'écran du Chapitre 2.
  void _allerAuChapitre2() {
    if (_navigationLancee || !mounted) return;
    _navigationLancee = true;
    if (_ambianceMiseEnPause) {
      _ambianceMiseEnPause = false;
      ref.read(audioServiceProvider).reprendre();
    }
    context.go(widget.routeSuivante);
  }

  @override
  void dispose() {
    if (_ambianceMiseEnPause) {
      ref.read(audioServiceProvider).reprendre();
    }
    _controller.removeListener(_surveillerFinLecture);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (_controller.value.isInitialized)
            Center(
              child: AspectRatio(
                aspectRatio: _controller.value.aspectRatio,
                child: VideoPlayer(_controller),
              ),
            ),
          // Overlay d'alerte discret pendant la lecture
          Positioned(
            bottom: 36,
            left: 24,
            right: 24,
            child: SafeArea(
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.75),
                  border: Border.all(color: Colors.redAccent),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  'ALERTE CRITIQUE — SURCHARGE SYSTÈME M-04',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.redAccent,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}