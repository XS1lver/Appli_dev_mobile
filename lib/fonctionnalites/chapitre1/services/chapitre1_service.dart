import 'dart:convert';

import 'package:http/http.dart' as http;

import '../modeles/scenario_chapitre1.dart';
import '../../../partage/services/leaderboard_service.dart';

final chapitre1Service = Chapitre1Service();

class Chapitre1Service {
  final http.Client _client = http.Client();

  Future<ScenarioChapitre1> charger() async {
    final response = await _client
        .get(_uri('/chapitre1'))
        .timeout(const Duration(seconds: 5));
    return ScenarioChapitre1.fromJson(_decodeResponse(response));
  }

  Future<bool> verifierBouton({required int etape, required int bouton}) async {
    final response = await _client
        .post(
          _uri('/chapitre1/boutons/verifier'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'etape': etape, 'bouton': bouton}),
        )
        .timeout(const Duration(seconds: 5));
    return _decodeResponse(response)['correct'] as bool;
  }

  Future<bool> verifierCombinaison({
    required int page,
    required List<String> combinaison,
  }) async {
    final response = await _client
        .post(
          _uri('/chapitre1/combinaisons/verifier'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'page': page, 'combinaison': combinaison}),
        )
        .timeout(const Duration(seconds: 5));
    return _decodeResponse(response)['correct'] as bool;
  }

  Uri _uri(String path) {
    final root = leaderboardService.apiRoot.endsWith('/')
        ? leaderboardService.apiRoot.substring(
            0,
            leaderboardService.apiRoot.length - 1,
          )
        : leaderboardService.apiRoot;
    return Uri.parse('$root$path');
  }

  Map<String, dynamic> _decodeResponse(http.Response response) {
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(body['error'] ?? 'Erreur du serveur');
    }
    return body;
  }
}
