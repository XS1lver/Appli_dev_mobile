import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../services/leaderboard_service.dart';

/// Chronomètre partagé affichant le temps écoulé depuis le début de la partie.
///
/// Lit l'horodatage de départ via [leaderboardService] pour rester continu
/// entre le Chapitre 1 et le Chapitre 2. Passer [actif] à `false` fige le compteur.
class Chronometre extends StatefulWidget {
  final bool actif;
  final Color couleur;

  const Chronometre({
    super.key,
    this.actif = true,
    this.couleur = const Color(0xFF55E7F5),
  });

  @override
  State<Chronometre> createState() => _ChronometreState();
}

class _ChronometreState extends State<Chronometre> {
  Timer? _timer;
  int? _debutMs;
  String _tempsAffiche = '00:00';

  @override
  void initState() {
    super.initState();
    final debutEnMemoire = leaderboardService.debutPartieMs;
    if (debutEnMemoire != null) {
      _debutMs = debutEnMemoire;
      _tempsAffiche = _formaterTemps(debutEnMemoire);
      if (widget.actif) {
        _demarrerTimer();
      }
    } else {
      _initialiser();
    }
  }

  /// Récupère l'heure de départ en mémoire ou depuis SharedPreferences, puis lance le tick.
  Future<void> _initialiser() async {
    final debut = await leaderboardService.chargerDebutPartie();
    if (!mounted) return;
    setState(() {
      _debutMs = debut;
      _tempsAffiche = _formaterTemps(debut);
    });
    if (widget.actif) {
      _demarrerTimer();
    }
  }

  /// Met à jour l'affichage toutes les secondes tant que la partie continue.
  void _demarrerTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => _mettreAJour(),
    );
  }

  /// Calcule le temps écoulé depuis [debutMs] et le formate en `MM:SS`.
  String _formaterTemps(int debutMs) {
    final elapsedMs = math.max(
      0,
      DateTime.now().millisecondsSinceEpoch - debutMs,
    );
    final elapsed = Duration(milliseconds: elapsedMs);
    final m = elapsed.inMinutes.toString().padLeft(2, '0');
    final s = (elapsed.inSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  void _mettreAJour() {
    if (!mounted || _debutMs == null) return;
    setState(() {
      _tempsAffiche = _formaterTemps(_debutMs!);
    });
  }

  @override
  void didUpdateWidget(Chronometre oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.actif) {
      _timer?.cancel();
      _timer = null;
      _mettreAJour();
    } else if (_timer == null && _debutMs != null) {
      _demarrerTimer();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.timer_outlined, color: widget.couleur, size: 15),
          const SizedBox(width: 5),
          Text(
            _tempsAffiche,
            style: TextStyle(
              color: widget.couleur,
              fontSize: 13,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.0,
            ),
          ),
        ],
      ),
    );
  }
}
