import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Provider Riverpod qui crée un seul [AudioService] pour toute l'application
/// et libère les lecteurs audio quand l'app se ferme.
final audioServiceProvider = Provider<AudioService>((ref) {
  final service = AudioService();
  ref.onDispose(service.dispose);
  return service;
});

/// Musiques d'ambiance disponibles (menu principal ou pendant une partie).
enum PisteAmbiance {
  menu('audios/Level_One_Sunrise.mp3'),
  partie('audios/Slow_Light_on_Stone.mp3');

  const PisteAmbiance(this.cheminAsset);
  final String cheminAsset;
}

/// Bruits d'ambiance continus selon l'époque où se trouve le joueur.
enum BruitFond {
  passe('audios/old_computer.wav'),
  futur('audios/server_sound.wav');

  const BruitFond(this.cheminAsset);
  final String cheminAsset;
}

/// Gère la musique d'ambiance, les bruits de fond par époque et les effets sonores.
class AudioService {
  // Niveaux sonores (de 0.0 à 1.0) équilibrés pour que tout reste audible.
  static const double _volumeNormal = 0.20;
  static const double _volumeBruitFond = 1.0;
  static const double _volumeBouton = 0.80;
  static const String _cheminSonBouton = 'audios/buttons.wav';

  // Indique à Android de superposer ce son sans couper la musique principale.
  static final AudioContext _contexteMixage = AudioContext(
    android: const AudioContextAndroid(
      contentType: AndroidContentType.sonification,
      usageType: AndroidUsageType.game,
      audioFocus: AndroidAudioFocus.none,
    ),
  );

  // Trois canaux séparés : musique, bruit de salle, et pool de clics rapides.
  final AudioPlayer _ambiancePlayer = AudioPlayer();
  final AudioPlayer _bruitFondPlayer = AudioPlayer();
  Future<AudioPool>? _boutonPoolFuture;
  AudioPool? _boutonPool;
  PisteAmbiance? _pisteEnCours;
  BruitFond? _bruitFondEnCours;
  bool _estEnPause = false;
  bool _estMuet = false;
  bool _estDispose = false;

  bool get estMuet => _estMuet;
  bool get estLance => _pisteEnCours != null;
  PisteAmbiance? get pisteEnCours => _pisteEnCours;
  BruitFond? get bruitFondEnCours => _bruitFondEnCours;

  /// Lance la musique du menu principal en boucle et coupe les bruits de salle.
  Future<void> demarrerMenu() async {
    _prechargerEffets();
    await arreterBruitFond();
    await _jouerPiste(PisteAmbiance.menu);
  }

  /// Lance la musique de partie en boucle, et optionnellement le bruit de fond d'époque.
  Future<void> demarrerAmbiance({BruitFond? bruitFond}) async {
    _prechargerEffets();
    await _jouerPiste(PisteAmbiance.partie);
    if (bruitFond != null) {
      await demarrerBruitFond(bruitFond);
    }
  }

  /// Lance le bruit de fond en boucle pour l'époque donnée (Passé ou Futur).
  Future<void> demarrerBruitFond(BruitFond bruit) async {
    if (_estDispose) return;
    if (_bruitFondEnCours == bruit && !_estEnPause) return;

    final ancienBruit = _bruitFondEnCours;
    _bruitFondEnCours = bruit;
    _estEnPause = false;

    try {
      if (ancienBruit != null && ancienBruit != bruit) {
        await _bruitFondPlayer.stop();
      }
      await _bruitFondPlayer.setAudioContext(_contexteMixage);
      await _bruitFondPlayer.setReleaseMode(ReleaseMode.loop);
      await _bruitFondPlayer.setVolume(_estMuet ? 0.0 : _volumeBruitFond);
      await _bruitFondPlayer.play(AssetSource(bruit.cheminAsset));
    } catch (e) {
      _bruitFondEnCours = null;
      debugPrint('Impossible de lancer le bruit de fond ($bruit) : $e');
    }
  }

  /// Arrête le bruit de fond d'époque en cours.
  Future<void> arreterBruitFond() async {
    if (_bruitFondEnCours == null) return;
    _bruitFondEnCours = null;
    try {
      await _bruitFondPlayer.stop();
    } catch (e) {
      debugPrint('Erreur lors de l\'arrêt du bruit de fond : $e');
    }
  }

  /// Joue le son de clic de bouton.
  Future<void> jouerBouton() async {
    if (_estMuet || _estDispose) return;
    try {
      final pool = await _obtenirBoutonPool();
      if (_estMuet || _estDispose) return;
      await pool.start(volume: _volumeBouton);
    } catch (e) {
      _boutonPoolFuture = null;
      debugPrint('Impossible de jouer le son de bouton : $e');
    }
  }

  /// Précharge le son de clic dès le démarrage pour éviter un délai au premier appui.
  Future<void> _prechargerEffets() async {
    if (_estDispose) return;
    try {
      await _obtenirBoutonPool();
    } catch (e) {
      _boutonPoolFuture = null;
      debugPrint('Préchargement audio bouton ignoré : $e');
    }
  }

  /// Crée ou récupère un pool de 4 lecteurs préchargés pour enchaîner les clics.
  Future<AudioPool> _obtenirBoutonPool() {
    return _boutonPoolFuture ??= AudioPool.create(
      source: AssetSource(_cheminSonBouton),
      minPlayers: 1,
      maxPlayers: 4,
      audioContext: _contexteMixage,
    ).then((pool) {
      if (_estDispose) {
        pool.dispose();
      } else {
        _boutonPool = pool;
      }
      return pool;
    });
  }

  /// Lance une musique d'ambiance en boucle (sans la relancer si elle joue déjà).
  Future<void> _jouerPiste(PisteAmbiance piste) async {
    if (_estDispose) return;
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

  /// Arrête toute musique d'ambiance et bruit de fond en cours.
  Future<void> arreterAmbiance() async {
    await arreterBruitFond();
    if (_pisteEnCours == null) return;
    _pisteEnCours = null;
    _estEnPause = false;
    try {
      await _ambiancePlayer.stop();
    } catch (e) {
      debugPrint('Erreur lors de l\'arrêt audio : $e');
    }
  }

  /// Met en pause la musique et le bruit de fond (ex: pendant une vidéo ou en arrière-plan).
  Future<void> mettreEnPause() async {
    if ((_pisteEnCours == null && _bruitFondEnCours == null) || _estEnPause) {
      return;
    }
    _estEnPause = true;
    try {
      if (_pisteEnCours != null) {
        await _ambiancePlayer.pause();
      }
      if (_bruitFondEnCours != null) {
        await _bruitFondPlayer.pause();
      }
    } catch (_) {
      _estEnPause = false;
    }
  }

  /// Relance la musique et le bruit de fond à l'endroit où ils avaient été mis en pause.
  Future<void> reprendre() async {
    if ((_pisteEnCours == null && _bruitFondEnCours == null) || !_estEnPause) {
      return;
    }
    _estEnPause = false;
    try {
      if (_pisteEnCours != null) {
        await _ambiancePlayer.resume();
      }
      if (_bruitFondEnCours != null) {
        await _bruitFondPlayer.resume();
      }
    } catch (_) {}
  }

  /// Coupe ou rétablit le son sur l'ensemble des lecteurs.
  Future<void> basculerMute() async {
    _estMuet = !_estMuet;
    try {
      await _ambiancePlayer.setVolume(_estMuet ? 0.0 : _volumeNormal);
      await _bruitFondPlayer.setVolume(_estMuet ? 0.0 : _volumeBruitFond);
    } catch (_) {}
  }

  /// Libère les ressources audio quand le provider est détruit.
  void dispose() {
    _estDispose = true;
    _ambiancePlayer.dispose();
    _bruitFondPlayer.dispose();
    _boutonPool?.dispose();
  }
}
