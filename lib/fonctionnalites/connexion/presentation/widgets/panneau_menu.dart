import 'package:flutter/material.dart';

import '../../../../noyau/theme/couleurs_epoques.dart';

/// En-tête du menu principal (badge de liaison, titre et sous-titre).
class EnteteMenuPrincipal extends StatelessWidget {
  const EnteteMenuPrincipal({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Petit badge en haut indiquant la connexion à la machine M-04.
        Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: const Color(0xCC060A0F),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: cyanMachine.withValues(alpha: 0.45)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Point lumineux cyan décoratif.
                Container(
                  width: 7,
                  height: 7,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: cyanMachine,
                  ),
                ),
                const SizedBox(width: 8),
                const Text(
                  'UNITÉ M-04  •  LIAISON TEMPORELLE',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.4,
                    color: cyanMachine,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        // Grand titre principal avec une ombre noire pour ressortir sur l'image.
        Text(
          'PROTOCOLE D\'INITIALISATION',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.bold,
            letterSpacing: 2.0,
            color: Colors.white,
            shadows: [
              Shadow(
                color: Colors.black.withValues(alpha: 0.9),
                blurRadius: 12,
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'TRANSMISSION ASYMÉTRIQUE PASSÉ ↔ FUTUR',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 11,
            color: Colors.white70,
            letterSpacing: 1.3,
          ),
        ),
      ],
    );
  }
}

/// Panneau sombre translucide réutilisé pour les blocs du menu principal.
class PanneauMenu extends StatelessWidget {
  final Widget child;
  final Color? bordure;
  final Color couleurFond;

  const PanneauMenu({
    super.key,
    required this.child,
    this.bordure,
    this.couleurFond = const Color(0xCC070B10),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: couleurFond,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: bordure ?? Colors.white.withValues(alpha: 0.16),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.45),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }
}

/// Style de champ texte terminal partagé sur le menu principal.
InputDecoration decorationChampMenu({
  required String label,
  String? hint,
  required IconData icone,
}) {
  final bordureNormale = OutlineInputBorder(
    borderRadius: BorderRadius.circular(8),
    borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.2)),
  );
  return InputDecoration(
    labelText: label,
    hintText: hint,
    labelStyle: const TextStyle(color: Colors.white70, fontSize: 13),
    hintStyle: const TextStyle(color: Colors.white38),
    prefixIcon: Icon(icone, color: cyanMachine),
    filled: true,
    fillColor: const Color(0xAA04070B),
    counterText: '',
    enabledBorder: bordureNormale,
    border: bordureNormale,
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: cyanMachine, width: 1.5),
    ),
  );
}
