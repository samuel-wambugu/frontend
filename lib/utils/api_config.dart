import 'package:flutter/foundation.dart';

class ApiConfig {
  static const String _productionBaseUrl =
      'https://backend-z0m4.onrender.com/api';

  // Override with: --dart-define=API_BASE_URL=http://192.168.1.50:8000/api
  static final String baseUrl = _resolveBaseUrl();

  // Auth endpoints
  static String get loginUrl => '$baseUrl/auth/login/';
  static String get loginVerifyOtpUrl => '$baseUrl/auth/login/verify-otp/';
  static String get loginResendOtpUrl => '$baseUrl/auth/login/resend-otp/';
  static String get registerUrl => '$baseUrl/users/register/';

  // User endpoints
  static String get profileUrl => '$baseUrl/users/profiles/';
  static String get profileMeUrl => '$baseUrl/users/profiles/me/';
  static String get profileUpdateFcmTokenUrl =>
      '$baseUrl/users/profiles/update_fcm_token/';
  static String get safeLocationsUrl => '$baseUrl/users/safe-locations/';

  // Voice recognition endpoints
  static String get voiceRecordingsUrl => '$baseUrl/voice/recordings/';
  static String get emergencyKeywordsUrl => '$baseUrl/voice/keywords/';

  // Alert endpoints
  static String get alertsUrl => '$baseUrl/alerts/alerts/';
  static String alertDeliveryStatusUrl(int alertId) =>
      '$baseUrl/alerts/alerts/$alertId/delivery_status/';
  static String alertRetryFailedChannelsUrl(int alertId) =>
      '$baseUrl/alerts/alerts/$alertId/retry_failed_channels/';
  static String get emergencyContactsUrl => '$baseUrl/alerts/contacts/';
  static String get removeSelfFromEmergencyContactsUrl =>
      '$baseUrl/alerts/contacts/remove_self/';
  static String get safeCheckinsUrl => '$baseUrl/alerts/checkins/';
  static String get liveSafetySessionsUrl => '$baseUrl/alerts/live-sessions/';
  static String get manualAlertUrl => '$baseUrl/alerts/alerts/manual/';

  // Sensor endpoints
  static String get sensorDevicesUrl => '$baseUrl/sensors/devices/';
  static String get sensorReadingsUrl => '$baseUrl/sensors/readings/';
  static String get submitSensorDataUrl => '$baseUrl/sensors/readings/submit/';

  // Incident endpoints
  static String get incidentsUrl => '$baseUrl/incidents/incidents/';

  // AI endpoints
  static String get aiTriageUrl => '$baseUrl/ai/incidents/triage/';
  static String get aiAuditUrl => '$baseUrl/ai/audits/';
  static String get aiChatbotTipsUrl => '$baseUrl/ai/chatbot/tips/';
  static String get aiContactOwnerUrl => '$baseUrl/ai/chatbot/contact-owner/';
  static String get aiOwnerInboxThreadsUrl => '$baseUrl/ai/inbox/threads/';
  static String get aiPermissionGrantsUrl => '$baseUrl/ai/permissions/grants/';

  // Request timeout
  static const Duration timeout = Duration(seconds: 30);

  static String _resolveBaseUrl() {
    const envBaseUrl = String.fromEnvironment('API_BASE_URL', defaultValue: '');
    if (envBaseUrl.trim().isNotEmpty) {
      return _normalize(envBaseUrl);
    }

    // Use hosted backend for production builds when no override is provided.
    if (kReleaseMode) {
      return _productionBaseUrl;
    }

    // Android emulators cannot reach host localhost directly.
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000/api';
    }

    return 'http://localhost:8000/api';
  }

  static String _normalize(String value) {
    var output = value.trim();
    while (output.endsWith('/')) {
      output = output.substring(0, output.length - 1);
    }
    if (!output.endsWith('/api')) {
      output = '$output/api';
    }
    return output;
  }
}
