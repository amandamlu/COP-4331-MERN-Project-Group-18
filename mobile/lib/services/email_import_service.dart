import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/email_import_model.dart';

const String emailApiBaseUrl = 'https://lamp.alugo.org';

class EmailApiException implements Exception {
  final String message;
  final int statusCode;
  final Map<String, dynamic>? match;

  EmailApiException({
    required this.message,
    required this.statusCode,
    this.match,
  });

  @override
  String toString() => message;
}

class EmailImportService {
  final String token;

  EmailImportService({required this.token});

  Map<String, String> get headers => {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      };

  Future<dynamic> _request(
    String method,
    String path, {
    Map<String, dynamic>? body,
  }) async {
    final uri = Uri.parse('$emailApiBaseUrl$path');

    http.Response response;

    switch (method) {
      case 'GET':
        response = await http.get(uri, headers: headers);
        break;

      case 'POST':
        response = await http.post(
          uri,
          headers: headers,
          body: jsonEncode(body ?? {}),
        );
        break;

      case 'PATCH':
        response = await http.patch(
          uri,
          headers: headers,
          body: jsonEncode(body ?? {}),
        );
        break;

      default:
        throw Exception('Unsupported HTTP method');
    }

    dynamic decoded;

    try {
      decoded = jsonDecode(response.body);
    } catch (_) {
      decoded = {};
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final message = decoded is Map
          ? decoded['message']?.toString() ??
              decoded['error']?.toString() ??
              'Request failed'
          : 'Request failed';

      throw EmailApiException(
        message: message,
        statusCode: response.statusCode,
        match: decoded is Map && decoded['match'] is Map
            ? Map<String, dynamic>.from(decoded['match'])
            : null,
      );
    }

    return decoded;
  }

  Future<String> getForwardingAddress() async {
    final result = await _request(
      'GET',
      '/api/email/forwarding-address',
    );

    if (result is Map) {
      return result['address']?.toString() ??
          result['forwardingAddress']?.toString() ??
          '';
    }

    return '';
  }

  Future<List<EmailImportRecord>> getImports() async {
    final result = await _request(
      'GET',
      '/api/email/imports?page=1&limit=50',
    );

    final list = result['data'] as List<dynamic>? ?? [];

    return list
        .map((item) => EmailImportRecord.fromJson(
              Map<String, dynamic>.from(item),
            ))
        .toList();
  }

  Future<EmailImportRecord> getImportDetails(String id) async {
    final result = await _request(
      'GET',
      '/api/email/imports/$id',
    );

    final data = result is Map && result['data'] is Map
        ? result['data']
        : result;

    return EmailImportRecord.fromJson(
      Map<String, dynamic>.from(data),
    );
  }

  Future<List<ApplicationLookup>> getApplications() async {
    final result = await _request(
      'GET',
      '/api/applications?limit=100',
    );

    final list = result is List
        ? result
        : (result['data'] as List<dynamic>? ?? []);

    return list
        .map((item) => ApplicationLookup.fromJson(
              Map<String, dynamic>.from(item),
            ))
        .toList();
  }

  Future<dynamic> editImport(
    String id,
    Map<String, dynamic> payload,
  ) async {
    return _request(
      'PATCH',
      '/api/email/imports/$id',
      body: payload,
    );
  }

  Future<dynamic> approveImport(
    String id, {
    Map<String, dynamic> payload = const {},
  }) async {
    return _request(
      'POST',
      '/api/email/imports/$id/approve',
      body: payload,
    );
  }

  Future<dynamic> dismissImport(String id) async {
    return _request(
      'POST',
      '/api/email/imports/$id/dismiss',
      body: {},
    );
  }
}