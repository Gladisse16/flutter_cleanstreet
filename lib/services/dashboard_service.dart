import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/dashboard_stats.dart';

class DashboardService {
  static const String _baseUrl = 'https://api.cleanstreet.app/api';

  // En développement, retourner les données mock
  static const bool _useMock = true;

  final String? _token;

  DashboardService({String? token}) : _token = token;

  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    if (_token != null) 'Authorization': 'Bearer $_token',
  };

  Future<DashboardStats> fetchStats() async {
    if (_useMock) {
      await Future.delayed(const Duration(milliseconds: 800));
      return DashboardStats.mock();
    }

    final response = await http.get(
      Uri.parse('$_baseUrl/admin/dashboard/stats'),
      headers: _headers,
    );

    if (response.statusCode == 200) {
      return DashboardStats.fromJson(jsonDecode(response.body));
    } else if (response.statusCode == 401) {
      throw Exception('Non autorisé — veuillez vous reconnecter');
    } else {
      throw Exception('Erreur serveur : ${response.statusCode}');
    }
  }

  Future<void> exportRapportPdf({
    required DateTime dateDebut,
    required DateTime dateFin,
    String? zoneId,
  }) async {
    final params = {
      'date_debut': dateDebut.toIso8601String(),
      'date_fin': dateFin.toIso8601String(),
      if (zoneId != null) 'zone_id': zoneId,
    };

    final uri = Uri.parse('$_baseUrl/admin/rapports/pdf')
        .replace(queryParameters: params);

    final response = await http.get(uri, headers: _headers);

    if (response.statusCode != 200) {
      throw Exception('Erreur export PDF : ${response.statusCode}');
    }
    // Sauvegarder le PDF — implémenter avec path_provider
  }
}