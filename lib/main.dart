import 'package:flutter/material.dart';

void main() {
  runApp(CleanStreetApp());
}

class CleanStreetApp extends StatelessWidget {
  CleanStreetApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CleanStreet Admin',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF10B981),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF8FAFC),
      ),
      home: AdminDashboardScreen(),
    );
  }
}

// ═══════════════════════════════════════════════════
// MODELS
// ═══════════════════════════════════════════════════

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
}

class ZoneStat {
  final String nom;
  final int total;
  final int resolus;
  final int priorite;

  ZoneStat({required this.nom, required this.total, required this.resolus, required this.priorite});

  double get tauxResolution => total > 0 ? (resolus / total) * 100 : 0;
}

class ActiviteJour {
  final String jour;
  final int nouveaux;
  final int resolus;

  ActiviteJour({required this.jour, required this.nouveaux, required this.resolus});
}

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

// ═══════════════════════════════════════════════════
// WIDGETS
// ═══════════════════════════════════════════════════

class KpiCard extends StatelessWidget {
  final String label;
  final String valeur;
  final IconData icone;
  final Color couleur;
  final String? sousTitre;

  const KpiCard({super.key, required this.label, required this.valeur, required this.icone, required this.couleur, this.sousTitre});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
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
                decoration: BoxDecoration(color: couleur.withOpacity(0.12), borderRadius: BorderRadius.circular(10)),
                child: Icon(icone, color: couleur, size: 20),
              ),
              if (sousTitre != null)
                Text(sousTitre!, style: TextStyle(fontSize: 11, color: Colors.grey[500])),
            ],
          ),
          const SizedBox(height: 14),
          Text(valeur, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w600, color: Color(0xFF1E293B))),
          const SizedBox(height: 4),
          Text(label, style: TextStyle(fontSize: 13, color: Colors.grey[500])),
        ],
      ),
    );
  }
}

class StatutBadge extends StatelessWidget {
  final StatutSignalement statut;
  const StatutBadge({super.key, required this.statut});

  @override
  Widget build(BuildContext context) {
    final label = statut == StatutSignalement.enAttente ? 'En attente' : statut == StatutSignalement.enCours ? 'En cours' : 'Résolu';
    final color = statut == StatutSignalement.enAttente ? const Color(0xFFF59E0B) : statut == StatutSignalement.enCours ? const Color(0xFF3B82F6) : const Color(0xFF10B981);
    final bg = statut == StatutSignalement.enAttente ? const Color(0xFFFEF3C7) : statut == StatutSignalement.enCours ? const Color(0xFFEFF6FF) : const Color(0xFFECFDF5);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: color)),
    );
  }
}

class ZoneProgressBar extends StatelessWidget {
  final ZoneStat zone;
  const ZoneProgressBar({super.key, required this.zone});

  Color get _prioriteColor => zone.priorite == 1 ? const Color(0xFFEF4444) : zone.priorite == 2 ? const Color(0xFFF59E0B) : const Color(0xFF10B981);
  String get _prioriteLabel => zone.priorite == 1 ? 'Haute' : zone.priorite == 2 ? 'Moyenne' : 'Normale';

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
              Text(zone.nom, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
              Row(children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(color: _prioriteColor.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
                  child: Text(_prioriteLabel, style: TextStyle(fontSize: 10, color: _prioriteColor)),
                ),
                const SizedBox(width: 8),
                Text('${zone.tauxResolution.toStringAsFixed(0)}%', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
              ]),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: taux,
              minHeight: 6,
              backgroundColor: Colors.grey.withOpacity(0.12),
              valueColor: AlwaysStoppedAnimation<Color>(taux >= 0.75 ? const Color(0xFF10B981) : const Color(0xFFF59E0B)),
            ),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('${zone.resolus} résolus', style: TextStyle(fontSize: 11, color: Colors.grey[500])),
              Text('${zone.total} total', style: TextStyle(fontSize: 11, color: Colors.grey[500])),
            ],
          ),
        ],
      ),
    );
  }
}

class ActiviteChart extends StatelessWidget {
  final List<ActiviteJour> data;
  const ActiviteChart({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) return const SizedBox.shrink();
    final maxVal = data.map((d) => d.nouveaux > d.resolus ? d.nouveaux : d.resolus).reduce((a, b) => a > b ? a : b).toDouble();
    return SizedBox(
      height: 120,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: data.map((jour) {
          final hN = maxVal > 0 ? (jour.nouveaux / maxVal) : 0.0;
          final hR = maxVal > 0 ? (jour.resolus / maxVal) : 0.0;
          return Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    AnimatedContainer(duration: const Duration(milliseconds: 600), curve: Curves.easeOut, width: 10, height: (hN * 80).clamp(4.0, 80.0), decoration: BoxDecoration(color: const Color(0xFF3B82F6), borderRadius: BorderRadius.circular(3))),
                    const SizedBox(width: 2),
                    AnimatedContainer(duration: const Duration(milliseconds: 600), curve: Curves.easeOut, width: 10, height: (hR * 80).clamp(4.0, 80.0), decoration: BoxDecoration(color: const Color(0xFF10B981), borderRadius: BorderRadius.circular(3))),
                  ],
                ),
                const SizedBox(height: 6),
                Text(jour.jour, style: TextStyle(fontSize: 10, color: Colors.grey[500])),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════
// SCREEN PRINCIPAL
// ═══════════════════════════════════════════════════

class AdminDashboardScreen extends StatefulWidget {
  AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  DashboardStats? _stats;
  bool _isLoading = true;
  int _selectedNavIndex = 0;

  @override
  void initState() {
    super.initState();
    _chargerStats();
  }

  Future<void> _chargerStats() async {
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 800));
    setState(() {
      _stats = DashboardStats.mock();
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: _buildAppBar(),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF10B981)))
          : RefreshIndicator(
        onRefresh: _chargerStats,
        color: const Color(0xFF10B981),
        child: _buildContenu(),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      title: Row(children: [
        Container(
          width: 32, height: 32,
          decoration: BoxDecoration(color: const Color(0xFF10B981), borderRadius: BorderRadius.circular(8)),
          child: const Icon(Icons.eco_rounded, color: Colors.white, size: 18),
        ),
        const SizedBox(width: 10),
        const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('CleanStreet', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF1E293B))),
          Text('Administration', style: TextStyle(fontSize: 11, color: Color(0xFF64748B))),
        ]),
      ]),
      actions: [
        IconButton(icon: const Icon(Icons.notifications_outlined, color: Color(0xFF64748B)), onPressed: () {}),
        Padding(
          padding: const EdgeInsets.only(right: 12),
          child: CircleAvatar(
            radius: 16,
            backgroundColor: const Color(0xFF10B981).withOpacity(0.15),
            child: const Text('A', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF10B981))),
          ),
        ),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(0.5),
        child: Container(height: 0.5, color: Colors.grey.withOpacity(0.2)),
      ),
    );
  }

  Widget _buildContenu() {
    final stats = _stats!;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(_salutation(), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Color(0xFF1E293B))),
              const SizedBox(height: 2),
              Text(_dateAujourdhui(), style: const TextStyle(fontSize: 13, color: Color(0xFF64748B))),
            ]),
            OutlinedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.download_outlined, size: 16),
              label: const Text('Rapport PDF', style: TextStyle(fontSize: 13)),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF10B981),
                side: const BorderSide(color: Color(0xFF10B981)),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        GridView.count(
          crossAxisCount: 2, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 1.5,
          children: [
            KpiCard(label: 'Total signalements', valeur: '${stats.totalSignalements}', icone: Icons.report_outlined, couleur: const Color(0xFF3B82F6), sousTitre: 'Tous temps'),
            KpiCard(label: 'Taux de résolution', valeur: '${stats.tauxResolution.toStringAsFixed(1)}%', icone: Icons.check_circle_outline, couleur: const Color(0xFF10B981), sousTitre: '7 derniers jours'),
            KpiCard(label: 'Temps moyen', valeur: '${stats.tempsMoyenResolutionH.toStringAsFixed(1)}h', icone: Icons.timer_outlined, couleur: const Color(0xFFF59E0B), sousTitre: 'Résolution'),
            KpiCard(label: 'Agents actifs', valeur: '${stats.agentsActifs}', icone: Icons.people_outline, couleur: const Color(0xFF8B5CF6), sousTitre: '${stats.zonesActives} zones'),
          ],
        ),
        const SizedBox(height: 16),
        _buildCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Statuts en temps réel', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
          const SizedBox(height: 16),
          Row(children: [
            _StatutChip(label: 'En attente', count: stats.enAttente, couleur: const Color(0xFFF59E0B), icone: Icons.schedule_outlined),
            const SizedBox(width: 8),
            _StatutChip(label: 'En cours', count: stats.enCours, couleur: const Color(0xFF3B82F6), icone: Icons.autorenew_outlined),
            const SizedBox(width: 8),
            _StatutChip(label: 'Résolus', count: stats.resolus, couleur: const Color(0xFF10B981), icone: Icons.check_circle_outline),
          ]),
        ])),
        const SizedBox(height: 16),
        _buildCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Activité — 7 derniers jours', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Row(children: [
            _dot(const Color(0xFF3B82F6), 'Nouveaux'),
            const SizedBox(width: 16),
            _dot(const Color(0xFF10B981), 'Résolus'),
          ]),
          const SizedBox(height: 16),
          ActiviteChart(data: stats.activite7Jours),
        ])),
        const SizedBox(height: 16),
        _buildCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Performances par zone', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          ...stats.statsParZone.map((z) => ZoneProgressBar(zone: z)),
        ])),
        const SizedBox(height: 16),
        _buildCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Derniers signalements', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          ...stats.signalementsRecents.map((s) => _SignalementTile(signalement: s)),
        ])),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.withOpacity(0.12), width: 0.5),
      ),
      child: child,
    );
  }

  Widget _dot(Color c, String label) {
    return Row(children: [
      Container(width: 10, height: 10, decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(2))),
      const SizedBox(width: 5),
      Text(label, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
    ]);
  }

  Widget _buildBottomNav() {
    return NavigationBar(
      selectedIndex: _selectedNavIndex,
      onDestinationSelected: (i) => setState(() => _selectedNavIndex = i),
      backgroundColor: Colors.white,
      indicatorColor: const Color(0xFF10B981).withOpacity(0.12),
      destinations: const [
        NavigationDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard, color: Color(0xFF10B981)), label: 'Dashboard'),
        NavigationDestination(icon: Icon(Icons.report_outlined), selectedIcon: Icon(Icons.report, color: Color(0xFF10B981)), label: 'Signalements'),
        NavigationDestination(icon: Icon(Icons.people_outline), selectedIcon: Icon(Icons.people, color: Color(0xFF10B981)), label: 'Équipes'),
        NavigationDestination(icon: Icon(Icons.map_outlined), selectedIcon: Icon(Icons.map, color: Color(0xFF10B981)), label: 'Zones'),
        NavigationDestination(icon: Icon(Icons.settings_outlined), selectedIcon: Icon(Icons.settings, color: Color(0xFF10B981)), label: 'Paramètres'),
      ],
    );
  }

  String _salutation() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Bonjour, Admin';
    if (h < 18) return 'Bon après-midi';
    return 'Bonsoir, Admin';
  }

  String _dateAujourdhui() {
    final jours = ['Lundi', 'Mardi', 'Mercredi', 'Jeudi', 'Vendredi', 'Samedi', 'Dimanche'];
    final mois = ['jan.', 'fév.', 'mars', 'avr.', 'mai', 'juin', 'juil.', 'août', 'sept.', 'oct.', 'nov.', 'déc.'];
    final now = DateTime.now();
    return '${jours[now.weekday - 1]} ${now.day} ${mois[now.month - 1]} ${now.year}';
  }
}

class _StatutChip extends StatelessWidget {
  final String label;
  final int count;
  final Color couleur;
  final IconData icone;

  const _StatutChip({required this.label, required this.count, required this.couleur, required this.icone});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(color: couleur.withOpacity(0.08), borderRadius: BorderRadius.circular(12)),
        child: Column(children: [
          Icon(icone, color: couleur, size: 20),
          const SizedBox(height: 6),
          Text('$count', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: couleur)),
          Text(label, textAlign: TextAlign.center, style: TextStyle(fontSize: 10, color: couleur.withOpacity(0.8))),
        ]),
      ),
    );
  }
}

class _SignalementTile extends StatelessWidget {
  final SignalementRecent signalement;
  const _SignalementTile({required this.signalement});

  String _tempsRelatif(DateTime date) {
    final diff = DateTime.now().difference(date);
    if (diff.inMinutes < 60) return 'Il y a ${diff.inMinutes} min';
    if (diff.inHours < 24) return 'Il y a ${diff.inHours}h';
    return 'Il y a ${diff.inDays}j';
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(children: [
        Container(
          width: 36, height: 36,
          decoration: BoxDecoration(color: const Color(0xFF3B82F6).withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
          child: Center(child: Text('#${signalement.id}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF3B82F6)))),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(signalement.description, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
          const SizedBox(height: 2),
          Row(children: [
            const Icon(Icons.place_outlined, size: 12, color: Color(0xFF94A3B8)),
            const SizedBox(width: 3),
            Text(signalement.zone, style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8))),
            const SizedBox(width: 8),
            const Icon(Icons.access_time_outlined, size: 12, color: Color(0xFF94A3B8)),
            const SizedBox(width: 3),
            Text(_tempsRelatif(signalement.dateCreation), style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8))),
          ]),
        ])),
        const SizedBox(width: 8),
        StatutBadge(statut: signalement.statut),
      ]),
    );
  }
}