import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/resource_model.dart';

const String resourceBaseUrl = 'https://lamp.alugo.org';

class ResourceService {
  final String token;

  ResourceService({required this.token});

  Future<List<ResourceItem>> getResources({
    String? category,
    String? query,
  }) async {
    final Map<String, String> queryParams = {};

    if (category != null && category != 'All') {
      queryParams['category'] = category;
    }

    if (query != null && query.trim().isNotEmpty) {
      queryParams['q'] = query.trim();
    }

    final uri = Uri.parse('$resourceBaseUrl/api/resources')
        .replace(queryParameters: queryParams.isEmpty ? null : queryParams);

    final response = await http.get(
      uri,
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to load resources (${response.statusCode})');
    }

    final decoded = jsonDecode(response.body);

    final List<dynamic> resources = decoded['resources'] ?? [];

    return resources
        .map((item) => ResourceItem.fromJson(item))
        .toList();
  }
}