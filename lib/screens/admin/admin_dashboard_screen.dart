import 'package:flutter/material.dart';
import '../../models/dashboard_stats.dart';
import '../../services/dashboard_service.dart';
import '../../widgets/dashboard_widgets.dart';

class AdminDashboardScreen extends StatefulWidget {
  final String? authToken;

  const AdminDashboardScreen({super.key, this.authToken});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  late final DashboardService _service;
  DashboardStats? _stats;
  bool _isLoading = true;
  String? _erreur;
  int _selectedNavIndex = 0;

  @override
  void initState() {
    super.initState();
    _service = DashboardService(token: widget.authToken);
    _chargerStats();
  }

  Future<void> _chargerStats() async {
    setState(() {
      _isLoading = true;
      _erreur = null;
    });
    try {
      final stats = await _service.fetchStats();
      setState(() {
        _stats = stats;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _erreur = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: _buildAppBar(),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF10B981)))
          : _erreur != null
          ? _buildErreur()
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
      title: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: const Color(0xFF10B981),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.eco_rounded, color: Colors.white, size: 18),
          ),
          const SizedBox(width: 10),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('CleanStreet',
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1E293B))),
              Text('Administration',
                  style: TextStyle(fontSize: 11, color: Color(0xFF64748B))),
            ],
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.notifications_outlined, color: Color(0xFF64748B)),
          onPressed: () {},
        ),
        Padding(
          padding: const EdgeInsets.only(right: 12),
          child: CircleAvatar(
            radius: 16,
            backgroundColor: const Color(0xFF10B981).withOpacity(0.15),
            child: const Text('A',
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF10B981))),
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
        // En-tête date
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _salutation(),
                  style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1E293B)),
                ),
                const SizedBox(height: 2),
                Text(
                  _dateAujourdhui(),
                  style: const TextStyle(fontSize: 13, color: Color(0xFF64748B)),
                ),
              ],
            ),
            OutlinedButton.icon(
              onPressed: () => _exporterRapport(),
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

        // KPIs principaux
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.5,
          children: [
            KpiCard(
              label: 'Total signalements',
              valeur: '${stats.totalSignalements}',
              icone: Icons.report_outlined,
              couleur: const Color(0xFF3B82F6),
              sousTitre: 'Tous temps',
            ),
            KpiCard(
              label: 'Taux de résolution',
              valeur: '${stats.tauxResolution.toStringAsFixed(1)}%',
              icone: Icons.check_circle_outline,
              couleur: const Color(0xFF10B981),
              sousTitre: '7 derniers jours',
            ),
            KpiCard(
              label: 'Temps moyen',
              valeur: '${stats.tempsMoyenResolutionH.toStringAsFixed(1)}h',
              icone: Icons.timer_outlined,
              couleur: const Color(0xFFF59E0B),
              sousTitre: 'Résolution',
            ),
            KpiCard(
              label: 'Agents actifs',
              valeur: '${stats.agentsActifs}',
              icone: Icons.people_outline,
              couleur: const Color(0xFF8B5CF6),
              sousTitre: '${stats.zonesActives} zones',
            ),
          ],
        ),

        const SizedBox(height: 20),

        // Statuts en temps réel
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.withOpacity(0.12), width: 0.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionTitle(titre: 'Statuts en temps réel'),
              const SizedBox(height: 16),
              Row(
                children: [
                  _StatutChip(
                    label: 'En attente',
                    count: stats.enAttente,
                    couleur: const Color(0xFFF59E0B),
                    icone: Icons.schedule_outlined,
                  ),
                  const SizedBox(width: 8),
                  _StatutChip(
                    label: 'En cours',
                    count: stats.enCours,
                    couleur: const Color(0xFF3B82F6),
                    icone: Icons.autorenew_outlined,
                  ),
                  const SizedBox(width: 8),
                  _StatutChip(
                    label: 'Résolus',
                    count: stats.resolus,
                    couleur: const Color(0xFF10B981),
                    icone: Icons.check_circle_outline,
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Graphique activité 7 jours
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.withOpacity(0.12), width: 0.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionTitle(titre: 'Activité — 7 derniers jours'),
              const SizedBox(height: 8),
              Row(
                children: [
                  _LegendeDot(couleur: const Color(0xFF3B82F6), label: 'Nouveaux'),
                  const SizedBox(width: 16),
                  _LegendeDot(couleur: const Color(0xFF10B981), label: 'Résolus'),
                ],
              ),
              const SizedBox(height: 16),
              ActiviteChart(data: stats.activite7Jours),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Performances par zone
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.withOpacity(0.12), width: 0.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionTitle(
                titre: 'Performances par zone',
                action: TextButton(
                  onPressed: () {},
                  child: const Text('Voir tout',
                      style: TextStyle(fontSize: 12, color: Color(0xFF10B981))),
                ),
              ),
              const SizedBox(height: 8),
              ...stats.statsParZone
                  .map((zone) => ZoneProgressBar(zone: zone))
                  .toList(),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Derniers signalements
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.withOpacity(0.12), width: 0.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionTitle(
                titre: 'Derniers signalements',
                action: TextButton(
                  onPressed: () {},
                  child: const Text('Voir tout',
                      style: TextStyle(fontSize: 12, color: Color(0xFF10B981))),
                ),
              ),
              const SizedBox(height: 8),
              ...stats.signalementsRecents
                  .map((s) => _SignalementTile(signalement: s))
                  .toList(),
            ],
          ),
        ),

        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildErreur() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.wifi_off_outlined, size: 48, color: Color(0xFF94A3B8)),
            const SizedBox(height: 16),
            const Text('Impossible de charger les données',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
            const SizedBox(height: 8),
            Text(_erreur ?? '',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8))),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _chargerStats,
              icon: const Icon(Icons.refresh_outlined, size: 18),
              label: const Text('Réessayer'),
              style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF10B981)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNav() {
    return NavigationBar(
      selectedIndex: _selectedNavIndex,
      onDestinationSelected: (i) => setState(() => _selectedNavIndex = i),
      backgroundColor: Colors.white,
      indicatorColor: const Color(0xFF10B981).withOpacity(0.12),
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.dashboard_outlined),
          selectedIcon: Icon(Icons.dashboard, color: Color(0xFF10B981)),
          label: 'Dashboard',
        ),
        NavigationDestination(
          icon: Icon(Icons.report_outlined),
          selectedIcon: Icon(Icons.report, color: Color(0xFF10B981)),
          label: 'Signalements',
        ),
        NavigationDestination(
          icon: Icon(Icons.people_outline),
          selectedIcon: Icon(Icons.people, color: Color(0xFF10B981)),
          label: 'Équipes',
        ),
        NavigationDestination(
          icon: Icon(Icons.map_outlined),
          selectedIcon: Icon(Icons.map, color: Color(0xFF10B981)),
          label: 'Zones',
        ),
        NavigationDestination(
          icon: Icon(Icons.settings_outlined),
          selectedIcon: Icon(Icons.settings, color: Color(0xFF10B981)),
          label: 'Paramètres',
        ),
      ],
    );
  }

  void _exporterRapport() {
    final now = DateTime.now();
    final debut = DateTime(now.year, now.month - 1, now.day);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Export PDF en cours de génération...'),
        backgroundColor: Color(0xFF10B981),
        behavior: SnackBarBehavior.floating,
      ),
    );
    _service.exportRapportPdf(dateDebut: debut, dateFin: now).then((_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Rapport PDF exporté avec succès'),
            backgroundColor: Color(0xFF10B981),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }).catchError((e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur : $e'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    });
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

// ─── Widgets internes ────────────────────────────────────────────────────────

class _StatutChip extends StatelessWidget {
  final String label;
  final int count;
  final Color couleur;
  final IconData icone;

  const _StatutChip({
    required this.label,
    required this.count,
    required this.couleur,
    required this.icone,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: couleur.withOpacity(0.08),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(icone, color: couleur, size: 20),
            const SizedBox(height: 6),
            Text('$count',
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: couleur)),
            Text(label,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 10, color: couleur.withOpacity(0.8))),
          ],
        ),
      ),
    );
  }
}

class _LegendeDot extends StatelessWidget {
  final Color couleur;
  final String label;

  const _LegendeDot({required this.couleur, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: couleur, borderRadius: BorderRadius.circular(2))),
        const SizedBox(width: 5),
        Text(label, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
      ],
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
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: const Color(0xFF3B82F6).withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Text('#${signalement.id}',
                  style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF3B82F6))),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(signalement.description,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                const SizedBox(height: 2),
                Row(
                  children: [
                    const Icon(Icons.place_outlined, size: 12, color: Color(0xFF94A3B8)),
                    const SizedBox(width: 3),
                    Text(signalement.zone,
                        style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8))),
                    const SizedBox(width: 8),
                    const Icon(Icons.access_time_outlined, size: 12, color: Color(0xFF94A3B8)),
                    const SizedBox(width: 3),
                    Text(_tempsRelatif(signalement.dateCreation),
                        style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8))),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          StatutBadge(statut: signalement.statut),
        ],
      ),
    );
  }
}