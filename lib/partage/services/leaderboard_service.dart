import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../modeles/score_leaderboard.dart';

/// Instance partagée pour le chronomètre de partie, la reprise et le classement.
final leaderboardService = LeaderboardService();

/// Gère :
/// - la sauvegarde du pseudo, de la route en cours et de l'heure de début de partie,
/// - l'envoi du temps final au serveur,
/// - la récupération du classement et la recherche d'un joueur.
class LeaderboardService {
  // Peut être remplacé à la compilation via --dart-define=LEADERBOARD_API_URL=...
  static const _apiRootOverride = String.fromEnvironment('LEADERBOARD_API_URL');
  static const _pseudoKey = 'leaderboard_pseudo';
  static const _debutPartieKey = 'leaderboard_debut_partie_ms';
  static const _scoreEnAttenteKey = 'leaderboard_score_en_attente';
  static const _routeEnCoursKey = 'partie_en_cours_route';

  final http.Client _client = http.Client();
  int? _debutPartieMs;
  String? derniereErreur;

  int? get debutPartieMs => _debutPartieMs;

  /// Adresse du serveur : sur émulateur Android, `10.0.2.2` pointe vers le PC hôte.
  String get apiRoot {
    if (_apiRootOverride.isNotEmpty) return _apiRootOverride;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:3000/api';
    }
    return 'http://localhost:3000/api';
  }

  /// Lit le dernier pseudonyme enregistré sur le téléphone.
  Future<String> chargerPseudo() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getString(_pseudoKey) ?? '';
  }

  /// Sauvegarde le pseudonyme saisi dans le menu principal.
  Future<void> enregistrerPseudo(String pseudo) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_pseudoKey, pseudo.trim());
  }

  /// Récupère l'heure de départ de la partie (en ms), ou la crée si absente.
  Future<int> chargerDebutPartie() async {
    if (_debutPartieMs != null) return _debutPartieMs!;
    final preferences = await SharedPreferences.getInstance();
    var debut = preferences.getInt(_debutPartieKey);
    if (debut == null) {
      debut = DateTime.now().millisecondsSinceEpoch;
      await preferences.setInt(_debutPartieKey, debut);
    }
    _debutPartieMs = debut;
    return debut;
  }

  /// Enregistre un nouveau départ de chronomètre pour une nouvelle partie.
  Future<void> demarrerPartie() async {
    final preferences = await SharedPreferences.getInstance();
    final maintenant = DateTime.now().millisecondsSinceEpoch;
    _debutPartieMs = maintenant;
    await preferences.setInt(_debutPartieKey, maintenant);
    await preferences.remove(_scoreEnAttenteKey);
  }

  /// Sauvegarde l'écran actuel (`/passe`, `/chapitre2/futur`, etc.) pour pouvoir reprendre.
  Future<void> enregistrerRouteEnCours(String route) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_routeEnCoursKey, route);
  }

  /// Retourne la route sauvegardée s'il existe bien une partie commencée.
  Future<String?> chargerRouteEnCours() async {
    final preferences = await SharedPreferences.getInstance();
    final route = preferences.getString(_routeEnCoursKey);
    if (route == null || preferences.getInt(_debutPartieKey) == null) {
      return null;
    }
    return route;
  }

  /// Efface la partie en cours (ex: abandon depuis le menu ou fin de jeu).
  Future<void> effacerRouteEnCours() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(_routeEnCoursKey);
  }

  /// Calcule la durée écoulée depuis le début de la partie et l'envoie au serveur.
  ///
  /// Si l'envoi échoue (hors ligne), le score reste gardé en attente pour réessayer.
  Future<bool> terminerPartie() async {
    final preferences = await SharedPreferences.getInstance();
    derniereErreur = null;
    var scoreEnAttente = preferences.getString(_scoreEnAttenteKey);
    if (scoreEnAttente == null) {
      final debutMs = _debutPartieMs ?? preferences.getInt(_debutPartieKey);
      final pseudo = preferences.getString(_pseudoKey)?.trim() ?? '';
      if (debutMs == null) {
        derniereErreur = 'Le début de partie est introuvable. Relancez une partie depuis le menu.';
        return false;
      }
      if (pseudo.length < 2) {
        derniereErreur = 'Le pseudo enregistré est invalide. Revenez au menu et saisissez-le à nouveau.';
        return false;
      }

      scoreEnAttente = jsonEncode({
        'pseudo': pseudo,
        'elapsedMs': DateTime.now().millisecondsSinceEpoch - debutMs,
      });
      await preferences.setString(_scoreEnAttenteKey, scoreEnAttente);
    }

    try {
      final response = await _client
          .post(
            _uri('/scores'),
            headers: {'Content-Type': 'application/json'},
            body: scoreEnAttente,
          )
          .timeout(const Duration(seconds: 5));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        await preferences.remove(_scoreEnAttenteKey);
        await preferences.remove(_debutPartieKey);
        await preferences.remove(_routeEnCoursKey);
        _debutPartieMs = null;
        return true;
      }
      try {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        derniereErreur = body['error']?.toString() ?? 'Réponse HTTP ${response.statusCode}';
      } catch (_) {
        derniereErreur = 'Réponse HTTP ${response.statusCode}';
      }
      return false;
    } catch (error) {
      derniereErreur = 'Connexion impossible vers $apiRoot ($error)';
      return false;
    }
  }

  /// Récupère le top 10 des meilleurs temps sur le serveur.
  Future<List<ScoreLeaderboard>> chargerClassement() async {
    final response = await _client
        .get(_uri('/leaderboard', {'limit': '10'}))
        .timeout(const Duration(seconds: 5));
    final body = _decodeResponse(response);
    return (body['scores'] as List<dynamic>)
        .map(
          (entry) => ScoreLeaderboard.fromJson(entry as Map<String, dynamic>),
        )
        .toList();
  }

  /// Cherche le meilleur score et le rang d'un joueur précis par son pseudo.
  Future<ScoreLeaderboard?> rechercherJoueur(String pseudo) async {
    final response = await _client
        .get(_uri('/leaderboard/search', {'pseudo': pseudo.trim()}))
        .timeout(const Duration(seconds: 5));
    final body = _decodeResponse(response);
    final player = body['player'];
    return player == null
        ? null
        : ScoreLeaderboard.fromJson(player as Map<String, dynamic>);
  }

  Uri _uri(String path, [Map<String, String>? queryParameters]) {
    final root = apiRoot.endsWith('/') ? apiRoot.substring(0, apiRoot.length - 1) : apiRoot;
    return Uri.parse('$root$path').replace(queryParameters: queryParameters);
  }

  Map<String, dynamic> _decodeResponse(http.Response response) {
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(body['error'] ?? 'Erreur du serveur');
    }
    return body;
  }
}
