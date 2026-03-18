class ApiConfig {
  // Development (local)
  static const String baseUrlDev = 'http://localhost:8000';

  // PRODUCTION - YOUR LIVE BACKEND
  static const String baseUrlProd = 'https://backend-z0m4.onrender.com';

  // Automatically use correct URL based on build mode
  static String get baseUrl {
    // Check if running in production (release mode)
    const bool isRelease = bool.fromEnvironment('dart.vm.product');
    return isRelease ? baseUrlProd : baseUrlDev;
  }

  // Helper method to get full URL
  static String getUrl(String endpoint) {
    return '$baseUrl/$endpoint';
  }
}
