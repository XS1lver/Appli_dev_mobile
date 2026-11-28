import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final audioServiceProvider = Provider<AudioService>((ref) {
  final service = AudioService();
  ref.onDispose(service.dispose);
  return service;
});

enum PisteAmbiance {
  menu('audios/Level_One_Sunrise.mp3'),
  partie('audios/Slow_Light_on_Stone.mp3');

  const PisteAmbiance(this.cheminAsset);
  final String cheminAsset;
}

/// Gère la musique d'ambiance du menu principal et des parties.
class AudioService {
  static const double _volumeNormal = 0.35;

  final AudioPlayer _ambiancePlayer = AudioPlayer();
  PisteAmbiance? _pisteEnCours;
  bool _estEnPause = false;
  bool _estMuet = false;

  bool get estMuet => _estMuet;
  bool get estLance => _pisteEnCours != null;
  PisteAmbiance? get pisteEnCours => _pisteEnCours;

  /// Lance la musique du menu principal en boucle.
  Future<void> demarrerMenu() => _jouerPiste(PisteAmbiance.menu);

  /// Lance la musique de partie en boucle.
  Future<void> demarrerAmbiance() => _jouerPiste(PisteAmbiance.partie);

  Future<void> _jouerPiste(PisteAmbiance piste) async {
    if (_pisteEnCours == piste && !_estEnPause) return;

    final anciennePiste = _pisteEnCours;
    _pisteEnCours = piste;
    _estEnPause = false;

    try {
      if (anciennePiste != null && anciennePiste != piste) {
        await _ambiancePlayer.stop();
      }
      await _ambiancePlayer.setReleaseMode(ReleaseMode.loop);
      await _ambiancePlayer.setVolume(_estMuet ? 0.0 : _volumeNormal);
      // AssetSource préfixe automatiquement par "assets/".
      await _ambiancePlayer.play(AssetSource(piste.cheminAsset));
    } catch (e) {
      _pisteEnCours = null;
      debugPrint('Impossible de lancer la musique ($piste) : $e');
    }
  }

  /// Arrête toute musique d'ambiance en cours.
  Future<void> arreterAmbiance() async {
    if (_pisteEnCours == null) return;
    _pisteEnCours = null;
    _estEnPause = false;
    try {
      await _ambiancePlayer.stop();
    } catch (e) {
      debugPrint('Erreur lors de l\'arrêt audio : $e');
    }
  }

  Future<void> mettreEnPause() async {
    if (_pisteEnCours == null || _estEnPause) return;
    _estEnPause = true;
    try {
      await _ambiancePlayer.pause();
    } catch (_) {
      _estEnPause = false;
    }
  }

  Future<void> reprendre() async {
    if (_pisteEnCours == null || !_estEnPause) return;
    _estEnPause = false;
    try {
      await _ambiancePlayer.resume();
    } catch (_) {}
  }

  Future<void> basculerMute() async {
    _estMuet = !_estMuet;
    try {
      await _ambiancePlayer.setVolume(_estMuet ? 0.0 : _volumeNormal);
    } catch (_) {}
  }

  void dispose() {
    _ambiancePlayer.dispose();
  }
}
