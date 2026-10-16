import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
// TODO: Ajuste les imports selon le nom de ton projet
import '../../fonctionnalites/connexion/presentation/ecran_connexion.dart';
import '../../fonctionnalites/joueur_passe/ecran_machine.dart';

final configurationRouteur = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const EcranConnexion(),
    ),
    GoRoute(
      path: '/passe',
      builder: (context, state) => const EcranMachinePasse(),
    ),
    GoRoute(
      path: '/futur',
      builder: (context, state) => const Scaffold(
        body: Center(child: Text('INTERFACE DU FUTUR : LE TERMINAL', style: TextStyle(fontSize: 24))),
      ),
    ),
  ],
);