import 'package:flutter/material.dart';
import '../models/dashboard_stats.dart';

// ─── Carte KPI ──────────────────────────────────────────────────────────────
class KpiCard extends StatelessWidget {
  final String label;
  final String valeur;
  final IconData icone;
  final Color couleur;
  final String? sousTitre;

  const KpiCard({
    super.key,
    required this.label,
    required this.valeur,
    required this.icone,
    required this.couleur,
    this.sousTitre,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.withOpacity(0.15), width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: couleur.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icone, color: couleur, size: 20),
              ),
              if (sousTitre != null)
                Text(sousTitre!, style: TextStyle(fontSize: 11, color: Colors.grey[500])),
            ],
          ),
          const SizedBox(height: 14),
          Text(valeur,
              style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context).colorScheme.onSurface)),
          const SizedBox(height: 4),
          Text(label,
              style: TextStyle(fontSize: 13, color: Colors.grey[500])),
        ],
      ),
    );
  }
}

// ─── Badge statut ────────────────────────────────────────────────────────────
class StatutBadge extends StatelessWidget {
  final StatutSignalement statut;

  const StatutBadge({super.key, required this.statut});

  @override
  Widget build(BuildContext context) {
    final config = switch (statut) {
      StatutSignalement.enAttente => (
      label: 'En attente',
      color: const Color(0xFFF59E0B),
      bg: const Color(0xFFFEF3C7),
      ),
      StatutSignalement.enCours => (
      label: 'En cours',
      color: const Color(0xFF3B82F6),
      bg: const Color(0xFFEFF6FF),
      ),
      StatutSignalement.resolu => (
      label: 'Résolu',
      color: const Color(0xFF10B981),
      bg: const Color(0xFFECFDF5),
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: config.bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        config.label,
        style: TextStyle(
            fontSize: 11, fontWeight: FontWeight.w500, color: config.color),
      ),
    );
  }
}

// ─── Barre de progression zone ───────────────────────────────────────────────
class ZoneProgressBar extends StatelessWidget {
  final ZoneStat zone;

  const ZoneProgressBar({super.key, required this.zone});

  Color get _prioriteColor => switch (zone.priorite) {
    1 => const Color(0xFFEF4444),
    2 => const Color(0xFFF59E0B),
    _ => const Color(0xFF10B981),
  };

  String get _prioriteLabel => switch (zone.priorite) {
    1 => 'Haute',
    2 => 'Moyenne',
    _ => 'Normale',
  };

  @override
  Widget build(BuildContext context) {
    final taux = zone.tauxResolution / 100;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(zone.nom,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: _prioriteColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(_prioriteLabel,
                        style: TextStyle(fontSize: 10, color: _prioriteColor)),
                  ),
                  const SizedBox(width: 8),
                  Text('${zone.tauxResolution.toStringAsFixed(0)}%',
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Theme.of(context).colorScheme.onSurface)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: taux,
              minHeight: 6,
              backgroundColor: Colors.grey.withOpacity(0.12),
              valueColor: AlwaysStoppedAnimation<Color>(
                taux >= 0.75 ? const Color(0xFF10B981) : const Color(0xFFF59E0B),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('${zone.resolus} résolus',
                  style: TextStyle(fontSize: 11, color: Colors.grey[500])),
              Text('${zone.total} total',
                  style: TextStyle(fontSize: 11, color: Colors.grey[500])),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── Mini graphique activité 7 jours ────────────────────────────────────────
class ActiviteChart extends StatelessWidget {
  final List<ActiviteJour> data;

  const ActiviteChart({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) return const SizedBox.shrink();

    final maxVal = data
        .map((d) => d.nouveaux > d.resolus ? d.nouveaux : d.resolus)
        .reduce((a, b) => a > b ? a : b)
        .toDouble();

    return SizedBox(
      height: 120,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: data.map((jour) {
          final hauteurNouveaux = maxVal > 0 ? (jour.nouveaux / maxVal) : 0.0;
          final hauteurResolus = maxVal > 0 ? (jour.resolus / maxVal) : 0.0;

          return Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    _Bar(hauteur: hauteurNouveaux, couleur: const Color(0xFF3B82F6)),
                    const SizedBox(width: 2),
                    _Bar(hauteur: hauteurResolus, couleur: const Color(0xFF10B981)),
                  ],
                ),
                const SizedBox(height: 6),
                Text(jour.jour,
                    style: TextStyle(fontSize: 10, color: Colors.grey[500])),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  final double hauteur;
  final Color couleur;

  const _Bar({required this.hauteur, required this.couleur});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOut,
      width: 10,
      height: (hauteur * 80).clamp(4.0, 80.0),
      decoration: BoxDecoration(
        color: couleur,
        borderRadius: BorderRadius.circular(3),
      ),
    );
  }
}

// ─── Titre de section ────────────────────────────────────────────────────────
class SectionTitle extends StatelessWidget {
  final String titre;
  final Widget? action;

  const SectionTitle({super.key, required this.titre, this.action});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(titre,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
        if (action != null) action!,
      ],
    );
  }
}