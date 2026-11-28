import 'dart:convert';

import 'package:http/http.dart' as http;

import '../modeles/scenario_objet.dart';
import '../../../partage/services/leaderboard_service.dart';

final questionService = QuestionService();

class QuestionService {
  final http.Client _client = http.Client();

  Future<List<ConceptObjet>> chargerQuestions() async {
    final response = await _client
        .get(_uri('/questions'))
        .timeout(const Duration(seconds: 5));
    final body = _decodeResponse(response);
    return (body['questions'] as List<dynamic>)
        .map((entry) => ConceptObjet.fromJson(entry as Map<String, dynamic>))
        .toList();
  }

  Future<bool> verifierReponse({
    required String questionId,
    required String type,
    required String answer,
  }) async {
    final response = await _client
        .post(
          _uri('/questions/$questionId/verify'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'type': type, 'answer': answer}),
        )
        .timeout(const Duration(seconds: 5));
    final body = _decodeResponse(response);
    return body['correct'] as bool;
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
