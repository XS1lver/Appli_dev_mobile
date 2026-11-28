import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final audioServiceProvider = Provider<AudioService>((ref) {
  final service = AudioService();
  ref.onDispose(service.dispose);
  return service;
});

/// Gère la musique d'ambiance du jeu.
class AudioService {
  final AudioPlayer _ambiancePlayer = AudioPlayer();
  bool _estLance = false;
  bool _estMuet = false;

  bool get estMuet => _estMuet;
  bool get estLance => _estLance;

  /// Lance la musique d'ambiance de partie en boucle si elle ne joue pas déjà.
  Future<void> demarrerAmbiance() async {
    if (_estLance) return;
    _estLance = true;

    try {
      await _ambiancePlayer.setReleaseMode(ReleaseMode.loop);
      await _ambiancePlayer.setVolume(_estMuet ? 0.0 : 0.35);
      // AssetSource préfixe automatiquement par "assets/".
      await _ambiancePlayer.play(AssetSource('audios/Slow_Light_on_Stone.mp3'));
    } catch (e) {
      _estLance = false;
      debugPrint('Impossible de lancer la musique d\'ambiance : $e');
    }
  }

  /// Arrête la musique de partie (ex. retour au menu principal).
  Future<void> arreterAmbiance() async {
    if (!_estLance) return;
    _estLance = false;
    try {
      await _ambiancePlayer.stop();
    } catch (e) {
      debugPrint('Erreur lors de l\'arrêt audio : $e');
    }
  }

  Future<void> mettreEnPause() async {
    if (!_estLance) return;
    try {
      await _ambiancePlayer.pause();
    } catch (_) {}
  }

  Future<void> reprendre() async {
    if (!_estLance) return;
    try {
      await _ambiancePlayer.resume();
    } catch (_) {}
  }

  Future<void> basculerMute() async {
    _estMuet = !_estMuet;
    try {
      await _ambiancePlayer.setVolume(_estMuet ? 0.0 : 0.35);
    } catch (_) {}
  }

  void dispose() {
    _ambiancePlayer.dispose();
  }
}
