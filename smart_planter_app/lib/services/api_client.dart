import 'dart:convert';

import 'package:http/http.dart' as http;

import '../data/storage/key_value_storage.dart';

class ApiClient {
  ApiClient({required this.baseUrl, required this.storage});

  final String baseUrl;
  final KeyValueStorage storage;

  Future<Map<String, dynamic>> get(
    String path, {
    bool authorized = false,
  }) async {
    final uri = Uri.parse('$baseUrl$path');
    final headers = await _headers(authorized);
    final response = await http.get(uri, headers: headers);
    return _decode(response);
  }

  Future<Map<String, dynamic>> post(
    String path, {
    Map<String, dynamic>? body,
    bool authorized = false,
  }) async {
    final uri = Uri.parse('$baseUrl$path');
    final headers = await _headers(authorized);
    final response = await http.post(
      uri,
      headers: headers,
      body: jsonEncode(body ?? {}),
    );
    return _decode(response);
  }

  Future<Map<String, String>> _headers(bool authorized) async {
    final headers = {'Content-Type': 'application/json'};
    if (!authorized) return headers;
    final token = await storage.read(PreferencesStorage.tokenKey);
    if (token != null) headers['Authorization'] = 'Bearer $token';
    return headers;
  }

  Map<String, dynamic> _decode(http.Response response) {
    try {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } catch (_) {
      return {};
    }
  }
}
