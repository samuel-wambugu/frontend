import '../utils/api_config.dart' as shared;

// Legacy compatibility wrapper. Prefer importing ../utils/api_config.dart.
class ApiConfig {
  static String get baseUrl => shared.ApiConfig.baseUrl;

  static Duration get timeout => shared.ApiConfig.timeout;

  static String getUrl(String endpoint) {
    var output = endpoint.trim();
    while (output.startsWith('/')) {
      output = output.substring(1);
    }
    while (output.endsWith('/')) {
      output = output.substring(0, output.length - 1);
    }
    return '$baseUrl/$output';
  }
}
