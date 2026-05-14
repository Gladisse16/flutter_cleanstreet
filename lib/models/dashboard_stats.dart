class DashboardStats {
  final int totalSignalements;
  final int enAttente;
  final int enCours;
  final int resolus;
  final double tauxResolution;
  final double tempsMoyenResolutionH;
  final int agentsActifs;
  final int zonesActives;
  final List<SignalementRecent> signalementsRecents;
  final List<ZoneStat> statsParZone;
  final List<ActiviteJour> activite7Jours;

  DashboardStats({
    required this.totalSignalements,
    required this.enAttente,
    required this.enCours,
    required this.resolus,
    required this.tauxResolution,
    required this.tempsMoyenResolutionH,
    required this.agentsActifs,
    required this.zonesActives,
    required this.signalementsRecents,
    required this.statsParZone,
    required this.activite7Jours,
  });

  factory DashboardStats.fromJson(Map<String, dynamic> json) {
    return DashboardStats(
      totalSignalements: json['total_signalements'] ?? 0,
      enAttente: json['en_attente'] ?? 0,
      enCours: json['en_cours'] ?? 0,
      resolus: json['resolus'] ?? 0,
      tauxResolution: (json['taux_resolution'] ?? 0.0).toDouble(),
      tempsMoyenResolutionH: (json['temps_moyen_h'] ?? 0.0).toDouble(),
      agentsActifs: json['agents_actifs'] ?? 0,
      zonesActives: json['zones_actives'] ?? 0,
      signalementsRecents: (json['signalements_recents'] as List<dynamic>? ?? [])
          .map((e) => SignalementRecent.fromJson(e))
          .toList(),
      statsParZone: (json['stats_par_zone'] as List<dynamic>? ?? [])
          .map((e) => ZoneStat.fromJson(e))
          .toList(),
      activite7Jours: (json['activite_7_jours'] as List<dynamic>? ?? [])
          .map((e) => ActiviteJour.fromJson(e))
          .toList(),
    );
  }

  // Données mock pour développement
  factory DashboardStats.mock() {
    return DashboardStats(
      totalSignalements: 248,
      enAttente: 42,
      enCours: 18,
      resolus: 188,
      tauxResolution: 75.8,
      tempsMoyenResolutionH: 6.4,
      agentsActifs: 12,
      zonesActives: 8,
      signalementsRecents: [
        SignalementRecent(id: 1, description: 'Déchets sur avenue Foch', zone: 'Zone Nord', statut: StatutSignalement.enAttente, dateCreation: DateTime.now().subtract(const Duration(hours: 2))),
        SignalementRecent(id: 2, description: 'Tags sur mur école primaire', zone: 'Zone Centre', statut: StatutSignalement.enCours, dateCreation: DateTime.now().subtract(const Duration(hours: 5))),
        SignalementRecent(id: 3, description: 'Poubelle renversée rue Molière', zone: 'Zone Est', statut: StatutSignalement.resolu, dateCreation: DateTime.now().subtract(const Duration(hours: 8))),
        SignalementRecent(id: 4, description: 'Nid-de-poule boulevard Victor Hugo', zone: 'Zone Sud', statut: StatutSignalement.enAttente, dateCreation: DateTime.now().subtract(const Duration(hours: 12))),
        SignalementRecent(id: 5, description: 'Encombrants trottoir rue Pasteur', zone: 'Zone Ouest', statut: StatutSignalement.enCours, dateCreation: DateTime.now().subtract(const Duration(days: 1))),
      ],
      statsParZone: [
        ZoneStat(nom: 'Zone Nord', total: 68, resolus: 52, priorite: 2),
        ZoneStat(nom: 'Zone Centre', total: 54, resolus: 38, priorite: 1),
        ZoneStat(nom: 'Zone Est', total: 47, resolus: 39, priorite: 3),
        ZoneStat(nom: 'Zone Sud', total: 43, resolus: 31, priorite: 2),
        ZoneStat(nom: 'Zone Ouest', total: 36, resolus: 28, priorite: 3),
      ],
      activite7Jours: [
        ActiviteJour(jour: 'Lun', nouveaux: 12, resolus: 8),
        ActiviteJour(jour: 'Mar', nouveaux: 18, resolus: 14),
        ActiviteJour(jour: 'Mer', nouveaux: 9, resolus: 11),
        ActiviteJour(jour: 'Jeu', nouveaux: 22, resolus: 17),
        ActiviteJour(jour: 'Ven', nouveaux: 15, resolus: 19),
        ActiviteJour(jour: 'Sam', nouveaux: 7, resolus: 5),
        ActiviteJour(jour: 'Dim', nouveaux: 4, resolus: 3),
      ],
    );
  }
}

enum StatutSignalement { enAttente, enCours, resolu }

class SignalementRecent {
  final int id;
  final String description;
  final String zone;
  final StatutSignalement statut;
  final DateTime dateCreation;

  SignalementRecent({
    required this.id,
    required this.description,
    required this.zone,
    required this.statut,
    required this.dateCreation,
  });

  factory SignalementRecent.fromJson(Map<String, dynamic> json) {
    return SignalementRecent(
      id: json['id'],
      description: json['description'],
      zone: json['zone'],
      statut: StatutSignalement.values.firstWhere(
            (s) => s.name == json['statut'],
        orElse: () => StatutSignalement.enAttente,
      ),
      dateCreation: DateTime.parse(json['created_at']),
    );
  }
}

class ZoneStat {
  final String nom;
  final int total;
  final int resolus;
  final int priorite;

  ZoneStat({required this.nom, required this.total, required this.resolus, required this.priorite});

  double get tauxResolution => total > 0 ? (resolus / total) * 100 : 0;

  factory ZoneStat.fromJson(Map<String, dynamic> json) {
    return ZoneStat(
      nom: json['nom'],
      total: json['total'],
      resolus: json['resolus'],
      priorite: json['priorite'],
    );
  }
}

class ActiviteJour {
  final String jour;
  final int nouveaux;
  final int resolus;

  ActiviteJour({required this.jour, required this.nouveaux, required this.resolus});

  factory ActiviteJour.fromJson(Map<String, dynamic> json) {
    return ActiviteJour(
      jour: json['jour'],
      nouveaux: json['nouveaux'],
      resolus: json['resolus'],
    );
  }
}