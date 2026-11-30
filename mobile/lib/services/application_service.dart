
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/application_model.dart';

const String baseUrl = 'https://lamp.alugo.org';

class ApplicationService {
  final String token;

  ApplicationService({required this.token});

  Map<String, String> get authHeaders => {
        'Authorization': 'Bearer $token',
      };

  Map<String, String> get jsonHeaders => {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      };

  Future<List<InternshipApplication>> getApplications() async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/applications?limit=100'),
      headers: authHeaders,
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List applications = data['data'] ?? [];

      return applications
          .map((app) => InternshipApplication.fromJson(app))
          .toList();
    }

    throw Exception('Failed to load applications: ${response.body}');
  }

  Future<Map<String, dynamic>> getStats() async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/applications/stats'),
      headers: authHeaders,
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }

    throw Exception('Failed to load statistics: ${response.body}');
  }

  Future<InternshipApplication> createApplication(
      Map<String, dynamic> payload) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/applications'),
      headers: jsonHeaders,
      body: jsonEncode(payload),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return InternshipApplication.fromJson(jsonDecode(response.body));
    }

    throw Exception('Failed to create application: ${response.body}');
  }

  Future<InternshipApplication> updateApplication(
      String id, Map<String, dynamic> payload) async {
    final response = await http.patch(
      Uri.parse('$baseUrl/api/applications/$id'),
      headers: jsonHeaders,
      body: jsonEncode(payload),
    );

    if (response.statusCode == 200) {
      return InternshipApplication.fromJson(jsonDecode(response.body));
    }

    throw Exception('Failed to update application: ${response.body}');
  }

  Future<void> deleteApplication(String id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/api/applications/$id'),
      headers: authHeaders,
    );

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Failed to delete application: ${response.body}');
    }
  }
}
