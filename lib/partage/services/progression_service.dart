import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../modeles/etat_jeu.dart';

/// Provider Riverpod donnant accès au service d'envoi de progression.
final progressionServiceProvider = Provider<ProgressionService>((ref) {
  return ProgressionService();
});

/// Envoie un rapport d'avancement au serveur de suivi, avec mise en file
/// d'attente locale sur le téléphone en cas de coupure réseau.
class ProgressionService {
  static const _cleFileAttente = 'rapports_progression_en_attente';

  static const String _urlEndpoint = 'https://100.123.75.62:3005/api/progression';

  /// Tente d'envoyer le [rapport] ; s'il échoue, le stocke pour plus tard.
  Future<bool> envoyerProgression(EtatSauvegardeJoueur rapport) async {
    try {
      final response = await http
          .post(
            Uri.parse(_urlEndpoint),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(rapport.toJson()),
          )
          .timeout(const Duration(seconds: 6));

      if (response.statusCode >= 200 && response.statusCode < 300) {
        await _retenterFileAttente();
        return true;
      }
    } catch (_) {
      // Hors ligne ou timeout : on met en file d'attente sans bloquer l'UX
    }

    await _ajouterFileAttente(rapport);
    return false;
  }

  Future<void> _ajouterFileAttente(EtatSauvegardeJoueur rapport) async {
    final prefs = await SharedPreferences.getInstance();
    final liste = prefs.getStringList(_cleFileAttente) ?? [];
    liste.add(jsonEncode(rapport.toJson()));
    await prefs.setStringList(_cleFileAttente, liste);
  }

  Future<void> _retenterFileAttente() async {
    final prefs = await SharedPreferences.getInstance();
    final liste = prefs.getStringList(_cleFileAttente) ?? [];
    if (liste.isEmpty) return;

    final restants = <String>[];
    for (final item in liste) {
      try {
        final res = await http
            .post(
              Uri.parse(_urlEndpoint),
              headers: {'Content-Type': 'application/json'},
              body: item,
            )
            .timeout(const Duration(seconds: 4));
        if (res.statusCode < 200 || res.statusCode >= 300) {
          restants.add(item);
        }
      } catch (_) {
        restants.add(item);
      }
    }
    await prefs.setStringList(_cleFileAttente, restants);
  }
}