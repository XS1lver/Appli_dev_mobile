import 'dart:convert';

import 'package:http/http.dart' as http;

import '../modeles/scenario_objet.dart';
import '../../../partage/services/leaderboard_service.dart';

/// Instance partagée du service réseau pour les énigmes du Chapitre 2.
final questionService = QuestionService();

/// Communique avec le serveur pour charger les énigmes du Chapitre 2 et
/// vérifier les codes (Passé) ou les réponses aux QCM (Futur).
class QuestionService {
  final http.Client _client = http.Client();

  /// Récupère la liste des étapes (concepts et questions) depuis le serveur.
  Future<List<ConceptObjet>> chargerQuestions() async {
    final response = await _client
        .get(_uri('/questions'))
        .timeout(const Duration(seconds: 5));
    final body = _decodeResponse(response);
    return (body['questions'] as List<dynamic>)
        .map((entry) => ConceptObjet.fromJson(entry as Map<String, dynamic>))
        .toList();
  }

  /// Vérifie auprès du serveur une saisie pour la question [questionId] :
  /// - [type] = `'code'` (Passé) ou `'choice'` (Futur),
  /// - [answer] = code tapé ou choix sélectionné.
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

  /// Construit l'URL complète à partir de l'adresse de base du serveur.
  Uri _uri(String path) {
    final root = leaderboardService.apiRoot.endsWith('/')
        ? leaderboardService.apiRoot.substring(
            0,
            leaderboardService.apiRoot.length - 1,
          )
        : leaderboardService.apiRoot;
    return Uri.parse('$root$path');
  }

  /// Décode le JSON reçu et lève une exception si la requête a échoué.
  Map<String, dynamic> _decodeResponse(http.Response response) {
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(body['error'] ?? 'Erreur du serveur');
    }
    return body;
  }
}
