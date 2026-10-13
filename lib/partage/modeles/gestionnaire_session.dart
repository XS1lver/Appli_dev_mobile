import 'package:flutter_riverpod/flutter_riverpod.dart';

// 1. Définition de l'état (ce qu'on veut mémoriser)
class EtatSession {
  final String codeSession;
  final String role; // 'passe', 'futur', ou '' (non défini)

  EtatSession({this.codeSession = '', this.role = ''});

  bool get estConnecte => codeSession.isNotEmpty && role.isNotEmpty;
}

// 2. Le Notifier (celui qui a le droit de modifier l'état)
class NotificateurSession extends Notifier<EtatSession> {
  @override
  EtatSession build() {
    return EtatSession(); // État initial : vide
  }

  void rejoindreSession(String code, String roleChoisi) {
    // On écrase l'ancien état par le nouveau
    state = EtatSession(codeSession: code, role: roleChoisi);
  }

  void deconnecter() {
    state = EtatSession();
  }
}

// 3. Le Provider (le point d'accès global pour l'UI)
final fournisseurSession = NotifierProvider<NotificateurSession, EtatSession>(() {
  return NotificateurSession();
});