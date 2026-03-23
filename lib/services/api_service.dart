import 'package:http/http.dart' as http;
import 'dart:convert';
import '../utils/api_config.dart';

class ApiService {
  String _normalizeEndpoint(String endpoint) {
    var output = endpoint.trim();
    while (output.startsWith('/')) {
      output = output.substring(1);
    }
    while (output.endsWith('/')) {
      output = output.substring(0, output.length - 1);
    }
    return output;
  }

  Uri _buildUri(String endpoint) {
    return Uri.parse('${ApiConfig.baseUrl}/${_normalizeEndpoint(endpoint)}/');
  }

  // GET request example
  Future<Map<String, dynamic>> get(String endpoint) async {
    try {
      final response = await http.get(
        _buildUri(endpoint),
        headers: {
          'Content-Type': 'application/json',
          // Add any auth headers if needed
        },
      ).timeout(ApiConfig.timeout);

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to load: ${response.statusCode}');
      }
    } catch (e) {
      print('API Error: $e');
      rethrow;
    }
  }

  // POST request example
  Future<Map<String, dynamic>> post(
      String endpoint, Map<String, dynamic> data) async {
    try {
      final response = await http
          .post(
            _buildUri(endpoint),
            headers: {'Content-Type': 'application/json'},
            body: json.encode(data),
          )
          .timeout(ApiConfig.timeout);

      return json.decode(response.body);
    } catch (e) {
      print('API Error: $e');
      rethrow;
    }
  }
}
