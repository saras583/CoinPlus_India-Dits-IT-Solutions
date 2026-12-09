import 'dart:convert';

import 'package:http/http.dart' as http;

class MarketService {
  MarketService({required this.baseUrl, http.Client? client})
    : _client = client ?? http.Client();

  final String baseUrl;
  final http.Client _client;

  Future<Map<String, dynamic>> getCoins() => _get('/coins');
  Future<Map<String, dynamic>> getCoin(String id) => _get('/coins/$id');

  Future<Map<String, dynamic>> getChart(String id, String range) =>
      _get('/coins/$id/chart', query: {'range': range});

  Future<Map<String, dynamic>> _get(
    String path, {
    Map<String, String>? query,
  }) async {
    final root = Uri.parse(baseUrl);
    final uri = root.replace(path: '${root.path}$path', queryParameters: query);
    final response = await _client
        .get(uri)
        .timeout(const Duration(seconds: 15));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Market server returned ${response.statusCode}.');
    }
    return jsonDecode(response.body) as Map<String, dynamic>;
  }
}
