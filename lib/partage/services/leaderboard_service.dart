import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../modeles/score_leaderboard.dart';

final leaderboardService = LeaderboardService();

class LeaderboardService {
  static const _apiRootOverride = String.fromEnvironment('LEADERBOARD_API_URL');
  static const _pseudoKey = 'leaderboard_pseudo';
  static const _debutPartieKey = 'leaderboard_debut_partie_ms';
  static const _scoreEnAttenteKey = 'leaderboard_score_en_attente';
  static const _routeEnCoursKey = 'partie_en_cours_route';

  final http.Client _client = http.Client();
  int? _debutPartieMs;
  String? derniereErreur;

  int? get debutPartieMs => _debutPartieMs;

  String get apiRoot {
    if (_apiRootOverride.isNotEmpty) return _apiRootOverride;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:3000/api';
    }
    return 'http://localhost:3000/api';
  }

  Future<String> chargerPseudo() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getString(_pseudoKey) ?? '';
  }

  Future<void> enregistrerPseudo(String pseudo) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_pseudoKey, pseudo.trim());
  }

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

  Future<void> demarrerPartie() async {
    final preferences = await SharedPreferences.getInstance();
    final maintenant = DateTime.now().millisecondsSinceEpoch;
    _debutPartieMs = maintenant;
    await preferences.setInt(_debutPartieKey, maintenant);
    await preferences.remove(_scoreEnAttenteKey);
  }

  Future<void> enregistrerRouteEnCours(String route) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_routeEnCoursKey, route);
  }

  Future<String?> chargerRouteEnCours() async {
    final preferences = await SharedPreferences.getInstance();
    final route = preferences.getString(_routeEnCoursKey);
    if (route == null || preferences.getInt(_debutPartieKey) == null) {
      return null;
    }
    return route;
  }

  Future<void> effacerRouteEnCours() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(_routeEnCoursKey);
  }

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
