import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../modeles/etat_jeu.dart';

final progressionServiceProvider = Provider<ProgressionService>((ref) {
  return ProgressionService();
});

class ProgressionService {
  static const _cleFileAttente = 'rapports_progression_en_attente';

  // TODO: Remplacer par l'URL réelle de ton endpoint backend
  static const String _urlEndpoint = 'https://TON_SERVEUR/api/progression';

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