import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/emergency_contact.dart';
import '../models/live_safety_session.dart';
import '../models/safe_checkin.dart';
import '../utils/api_config.dart';
import 'auth_service.dart';

class AlertService {
  final AuthService _authService = AuthService();

  String _extractApiError(http.Response response, String fallback) {
    try {
      final body = jsonDecode(response.body);
      if (body is Map<String, dynamic>) {
        final parts = <String>[];
        body.forEach((key, value) {
          if (value is List) {
            final message = value.map((v) => v.toString()).join(', ');
            parts.add('$key: $message');
          } else {
            parts.add('$key: ${value.toString()}');
          }
        });
        if (parts.isNotEmpty) {
          return parts.join(' | ');
        }
      }
      return response.body.isNotEmpty ? response.body : fallback;
    } catch (_) {
      return response.body.isNotEmpty ? response.body : fallback;
    }
  }

  Future<Map<String, String>> _getHeaders() async {
    return _authService.getAuthHeaders();
  }

  Future<Map<String, dynamic>> sendManualAlertDetailed({
    required String message,
    Map<String, dynamic>? location,
    int priority = 5,
  }) async {
    final headers = await _getHeaders();
    final response = await http
        .post(
          Uri.parse(ApiConfig.manualAlertUrl),
          headers: headers,
          body: jsonEncode({
            'message': message,
            if (location != null) 'location': location,
            'priority': priority,
          }),
        )
        .timeout(ApiConfig.timeout);

    if (response.statusCode != 201) {
      throw Exception('Failed to send manual alert: ${response.body}');
    }

    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Future<bool> sendManualAlert({
    required String message,
    Map<String, dynamic>? location,
    int priority = 5,
  }) async {
    try {
      await sendManualAlertDetailed(
        message: message,
        location: location,
        priority: priority,
      );
      return true;
    } catch (e) {
      debugPrint('Error sending alert: $e');
      return false;
    }
  }

  Future<Map<String, dynamic>> getAlertDeliveryStatus(int alertId) async {
    final headers = await _getHeaders();
    final response = await http
        .get(Uri.parse(ApiConfig.alertDeliveryStatusUrl(alertId)),
            headers: headers)
        .timeout(ApiConfig.timeout);

    if (response.statusCode != 200) {
      throw Exception('Failed to load delivery status: ${response.body}');
    }

    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> retryFailedChannels(int alertId) async {
    final headers = await _getHeaders();
    final response = await http
        .post(Uri.parse(ApiConfig.alertRetryFailedChannelsUrl(alertId)),
            headers: headers)
        .timeout(ApiConfig.timeout);

    if (response.statusCode != 200) {
      throw Exception('Failed to retry failed channels: ${response.body}');
    }

    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Future<List<dynamic>> getRecentAlerts() async {
    try {
      final headers = await _getHeaders();
      final response = await http
          .get(
            Uri.parse('${ApiConfig.alertsUrl}recent/'),
            headers: headers,
          )
          .timeout(ApiConfig.timeout);

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }

      return [];
    } catch (e) {
      debugPrint('Error fetching alerts: $e');
      return [];
    }
  }

  Future<List<SafeCheckIn>> getSafeCheckIns() async {
    final headers = await _getHeaders();
    final response = await http
        .get(Uri.parse(ApiConfig.safeCheckinsUrl), headers: headers)
        .timeout(ApiConfig.timeout);

    if (response.statusCode != 200) {
      throw Exception('Failed to load safe check-ins: ${response.body}');
    }

    final data = jsonDecode(response.body) as List<dynamic>;
    return data
        .map((item) => SafeCheckIn.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<SafeCheckIn> createSafeCheckIn({
    required String title,
    required DateTime scheduledFor,
    required int graceMinutes,
    String note = '',
    String destination = '',
    Map<String, dynamic>? locationSnapshot,
  }) async {
    final headers = await _getHeaders();
    final response = await http
        .post(
          Uri.parse(ApiConfig.safeCheckinsUrl),
          headers: headers,
          body: jsonEncode({
            'title': title,
            'note': note,
            'scheduled_for': scheduledFor.toUtc().toIso8601String(),
            'grace_minutes': graceMinutes,
            'destination': destination,
            if (locationSnapshot != null) 'location_snapshot': locationSnapshot,
          }),
        )
        .timeout(ApiConfig.timeout);

    if (response.statusCode != 201) {
      throw Exception('Failed to create safe check-in: ${response.body}');
    }

    return SafeCheckIn.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>);
  }

  Future<SafeCheckIn> completeSafeCheckIn(int id, {String note = ''}) async {
    final headers = await _getHeaders();
    final response = await http
        .post(
          Uri.parse('${ApiConfig.safeCheckinsUrl}$id/complete/'),
          headers: headers,
          body: jsonEncode({'note': note}),
        )
        .timeout(ApiConfig.timeout);

    if (response.statusCode != 200) {
      throw Exception('Failed to complete safe check-in: ${response.body}');
    }

    return SafeCheckIn.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>);
  }

  Future<SafeCheckIn> cancelSafeCheckIn(int id, {String note = ''}) async {
    final headers = await _getHeaders();
    final response = await http
        .post(
          Uri.parse('${ApiConfig.safeCheckinsUrl}$id/cancel/'),
          headers: headers,
          body: jsonEncode({'note': note}),
        )
        .timeout(ApiConfig.timeout);

    if (response.statusCode != 200) {
      throw Exception('Failed to cancel safe check-in: ${response.body}');
    }

    return SafeCheckIn.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>);
  }

  Future<List<LiveSafetySession>> getLiveSafetySessions() async {
    final headers = await _getHeaders();
    final response = await http
        .get(Uri.parse(ApiConfig.liveSafetySessionsUrl), headers: headers)
        .timeout(ApiConfig.timeout);

    if (response.statusCode != 200) {
      throw Exception('Failed to load live safety sessions: ${response.body}');
    }

    final data = jsonDecode(response.body) as List<dynamic>;
    return data
        .map((item) => LiveSafetySession.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<List<EmergencyContact>> getEmergencyContacts() async {
    final headers = await _getHeaders();
    final response = await http
        .get(Uri.parse(ApiConfig.emergencyContactsUrl), headers: headers)
        .timeout(ApiConfig.timeout);

    if (response.statusCode != 200) {
      throw Exception('Failed to load emergency contacts: ${response.body}');
    }

    final data = jsonDecode(response.body) as List<dynamic>;
    return data
        .map((item) => EmergencyContact.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<EmergencyContact> updateEmergencyContact(
    int id,
    Map<String, dynamic> payload,
  ) async {
    final headers = await _getHeaders();
    final response = await http
        .patch(
          Uri.parse('${ApiConfig.emergencyContactsUrl}$id/'),
          headers: headers,
          body: jsonEncode(payload),
        )
        .timeout(ApiConfig.timeout);

    if (response.statusCode != 200) {
      throw Exception(
        'Failed to update emergency contact: ${_extractApiError(response, 'Unknown error')}',
      );
    }

    return EmergencyContact.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  Future<EmergencyContact> createEmergencyContact(
    EmergencyContact contact,
  ) async {
    final headers = await _getHeaders();
    final response = await http
        .post(
          Uri.parse(ApiConfig.emergencyContactsUrl),
          headers: headers,
          body: jsonEncode(contact.toJson()),
        )
        .timeout(ApiConfig.timeout);

    if (response.statusCode != 201) {
      throw Exception(
        'Failed to create emergency contact: ${_extractApiError(response, 'Unknown error')}',
      );
    }

    return EmergencyContact.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  Future<void> deleteEmergencyContact(int id) async {
    final headers = await _getHeaders();
    final response = await http
        .delete(
          Uri.parse('${ApiConfig.emergencyContactsUrl}$id/'),
          headers: headers,
        )
        .timeout(ApiConfig.timeout);

    if (response.statusCode != 204) {
      throw Exception('Failed to delete emergency contact: ${response.body}');
    }
  }

  Future<void> setPrimaryEmergencyContact(int id) async {
    final headers = await _getHeaders();
    final response = await http
        .post(
          Uri.parse('${ApiConfig.emergencyContactsUrl}$id/set_primary/'),
          headers: headers,
          body: jsonEncode({}),
        )
        .timeout(ApiConfig.timeout);

    if (response.statusCode != 200) {
      throw Exception('Failed to set primary contact: ${response.body}');
    }
  }

  Future<Map<String, dynamic>> notifyTrustedCircleContacts({
    String message = '',
  }) async {
    final headers = await _getHeaders();
    final response = await http
        .post(
          Uri.parse('${ApiConfig.emergencyContactsUrl}notify_trusted_circle/'),
          headers: headers,
          body: jsonEncode({'message': message}),
        )
        .timeout(ApiConfig.timeout);

    if (response.statusCode != 200) {
      throw Exception('Failed to notify trusted circle: ${response.body}');
    }

    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Future<int> clearTrustedCircleContacts() async {
    final headers = await _getHeaders();
    final response = await http
        .post(
          Uri.parse('${ApiConfig.emergencyContactsUrl}clear_trusted_circle/'),
          headers: headers,
          body: jsonEncode({}),
        )
        .timeout(ApiConfig.timeout);

    if (response.statusCode != 200) {
      throw Exception('Failed to clear trusted circle: ${response.body}');
    }

    final payload = jsonDecode(response.body) as Map<String, dynamic>;
    return (payload['cleared'] ?? 0) as int;
  }

  Future<int> removeSelfFromEmergencyContacts() async {
    final headers = await _getHeaders();
    final response = await http
        .post(
          Uri.parse(ApiConfig.removeSelfFromEmergencyContactsUrl),
          headers: headers,
          body: jsonEncode({}),
        )
        .timeout(ApiConfig.timeout);

    if (response.statusCode != 200) {
      throw Exception(
          'Failed to remove self from emergency contacts: ${response.body}');
    }

    final payload = jsonDecode(response.body) as Map<String, dynamic>;
    return (payload['removed'] ?? 0) as int;
  }

  Future<LiveSafetySession> createLiveSafetySession({
    required String title,
    required DateTime expiresAt,
    required int checkInIntervalMinutes,
    String note = '',
    String destination = '',
    Map<String, dynamic>? currentLocation,
    List<int> trustedContactIds = const [],
  }) async {
    final headers = await _getHeaders();
    final response = await http
        .post(
          Uri.parse(ApiConfig.liveSafetySessionsUrl),
          headers: headers,
          body: jsonEncode({
            'title': title,
            'note': note,
            'destination': destination,
            'expires_at': expiresAt.toUtc().toIso8601String(),
            'check_in_interval_minutes': checkInIntervalMinutes,
            if (currentLocation != null) 'current_location': currentLocation,
            'trusted_contact_ids': trustedContactIds,
          }),
        )
        .timeout(ApiConfig.timeout);

    if (response.statusCode != 201) {
      throw Exception('Failed to create live safety session: ${response.body}');
    }

    return LiveSafetySession.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  Future<LiveSafetySession> pingLiveSafetySession(
    int id, {
    String note = '',
    Map<String, dynamic>? location,
  }) async {
    final headers = await _getHeaders();
    final response = await http
        .post(
          Uri.parse('${ApiConfig.liveSafetySessionsUrl}$id/ping/'),
          headers: headers,
          body: jsonEncode({
            'note': note,
            if (location != null) 'location': location,
          }),
        )
        .timeout(ApiConfig.timeout);

    if (response.statusCode != 200) {
      throw Exception('Failed to ping live safety session: ${response.body}');
    }

    return LiveSafetySession.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  Future<LiveSafetySession> completeLiveSafetySession(int id,
      {String note = ''}) async {
    final headers = await _getHeaders();
    final response = await http
        .post(
          Uri.parse('${ApiConfig.liveSafetySessionsUrl}$id/complete/'),
          headers: headers,
          body: jsonEncode({'note': note}),
        )
        .timeout(ApiConfig.timeout);

    if (response.statusCode != 200) {
      throw Exception(
          'Failed to complete live safety session: ${response.body}');
    }

    return LiveSafetySession.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  Future<LiveSafetySession> cancelLiveSafetySession(int id,
      {String note = ''}) async {
    final headers = await _getHeaders();
    final response = await http
        .post(
          Uri.parse('${ApiConfig.liveSafetySessionsUrl}$id/cancel/'),
          headers: headers,
          body: jsonEncode({'note': note}),
        )
        .timeout(ApiConfig.timeout);

    if (response.statusCode != 200) {
      throw Exception('Failed to cancel live safety session: ${response.body}');
    }

    return LiveSafetySession.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  Future<LiveSafetySession> setSessionTrustedCircle(
    int id,
    List<int> contactIds,
  ) async {
    final headers = await _getHeaders();
    final response = await http
        .post(
          Uri.parse(
              '${ApiConfig.liveSafetySessionsUrl}$id/set_trusted_circle/'),
          headers: headers,
          body: jsonEncode({'contact_ids': contactIds}),
        )
        .timeout(ApiConfig.timeout);

    if (response.statusCode != 200) {
      throw Exception('Failed to assign trusted circle: ${response.body}');
    }

    return LiveSafetySession.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  Future<Map<String, dynamic>> notifySessionTrustedCircle(
    int id, {
    String message = '',
  }) async {
    final headers = await _getHeaders();
    final response = await http
        .post(
          Uri.parse(
              '${ApiConfig.liveSafetySessionsUrl}$id/notify_trusted_circle/'),
          headers: headers,
          body: jsonEncode({'message': message}),
        )
        .timeout(ApiConfig.timeout);

    if (response.statusCode != 200) {
      throw Exception('Failed to notify trusted circle: ${response.body}');
    }

    return jsonDecode(response.body) as Map<String, dynamic>;
  }
}
