import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/ai_audit_record.dart';
import '../models/ai_owner_inbox_message.dart';
import '../models/ai_owner_inbox_thread.dart';
import '../models/incident_journal_entry.dart';
import '../models/ai_triage_result.dart';
import '../models/incident.dart';
import '../models/incident_timeline_event.dart';
import '../models/safety_chatbot_response.dart';
import '../utils/api_config.dart';
import 'auth_service.dart';

class IncidentService {
  final AuthService _authService = AuthService();

  Future<List<Incident>> fetchIncidents() async {
    final response = await http
        .get(
          Uri.parse(ApiConfig.incidentsUrl),
          headers: await _authService.getAuthHeaders(),
        )
        .timeout(ApiConfig.timeout);

    if (response.statusCode != 200) {
      throw Exception('Failed to load incidents: ${response.body}');
    }

    final data = jsonDecode(response.body) as List<dynamic>;
    return data
        .map((item) => Incident.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<Incident> createIncident(Incident incident) async {
    final response = await http
        .post(
          Uri.parse(ApiConfig.incidentsUrl),
          headers: await _authService.getAuthHeaders(),
          body: jsonEncode(incident.toJson()),
        )
        .timeout(ApiConfig.timeout);

    if (response.statusCode != 201) {
      throw Exception('Failed to create incident: ${response.body}');
    }

    return Incident.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }

  Future<AiTriageResult> triageIncident(int incidentId,
      {bool dryRun = true}) async {
    final response = await http
        .post(
          Uri.parse(ApiConfig.aiTriageUrl),
          headers: await _authService.getAuthHeaders(),
          body: jsonEncode({
            'incident_id': incidentId,
            'dry_run': dryRun,
            'sensor_limit': 5,
          }),
        )
        .timeout(ApiConfig.timeout);

    if (response.statusCode != 200) {
      throw Exception('Failed to triage incident: ${response.body}');
    }

    return AiTriageResult.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>);
  }

  Future<List<AiAuditRecord>> fetchAuditHistory() async {
    final response = await http
        .get(
          Uri.parse(ApiConfig.aiAuditUrl),
          headers: await _authService.getAuthHeaders(),
        )
        .timeout(ApiConfig.timeout);

    if (response.statusCode != 200) {
      throw Exception('Failed to load AI audit history: ${response.body}');
    }

    final data = jsonDecode(response.body) as List<dynamic>;
    return data
        .map((item) => AiAuditRecord.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<SafetyChatbotResponse> fetchSafetyTips({
    required String message,
    Map<String, dynamic>? location,
    String language = 'en',
  }) async {
    final response = await http
        .post(
          Uri.parse(ApiConfig.aiChatbotTipsUrl),
          headers: await _authService.getAuthHeaders(),
          body: jsonEncode({
            'message': message,
            if (location != null) 'location': location,
            'language': language,
          }),
        )
        .timeout(ApiConfig.timeout);

    if (response.statusCode != 200) {
      throw Exception('Failed to fetch safety tips: ${response.body}');
    }

    return SafetyChatbotResponse.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  Future<Map<String, dynamic>> contactAiOwner({
    required String message,
    String conversationSummary = '',
  }) async {
    final response = await http
        .post(
          Uri.parse(ApiConfig.aiContactOwnerUrl),
          headers: await _authService.getAuthHeaders(),
          body: jsonEncode({
            'message': message,
            'conversation_summary': conversationSummary,
          }),
        )
        .timeout(ApiConfig.timeout);

    if (response.statusCode != 200) {
      throw Exception('Failed to contact AI owner: ${response.body}');
    }

    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Future<bool> hasAiFullAccess() async {
    final response = await http
        .get(
          Uri.parse(ApiConfig.aiPermissionGrantsUrl),
          headers: await _authService.getAuthHeaders(),
        )
        .timeout(ApiConfig.timeout);

    if (response.statusCode != 200) {
      throw Exception('Failed to load AI permissions: ${response.body}');
    }

    final data = jsonDecode(response.body);
    if (data is! List<dynamic>) {
      return false;
    }

    for (final item in data) {
      if (item is! Map<String, dynamic>) {
        continue;
      }

      final isActive = item['is_active'] == true;
      final canUseAllFeatures = item['can_use_all_features'] == true;
      if (isActive && canUseAllFeatures) {
        return true;
      }
    }

    return false;
  }

  Future<List<AiOwnerInboxThread>> fetchOwnerInboxThreads() async {
    final response = await http
        .get(
          Uri.parse(ApiConfig.aiOwnerInboxThreadsUrl),
          headers: await _authService.getAuthHeaders(),
        )
        .timeout(ApiConfig.timeout);

    if (response.statusCode != 200) {
      throw Exception('Failed to load owner inbox threads: ${response.body}');
    }

    final data = jsonDecode(response.body) as List<dynamic>;
    return data
        .map(
            (item) => AiOwnerInboxThread.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<AiOwnerInboxThread> fetchOwnerInboxThreadDetail(int threadId) async {
    final response = await http
        .get(
          Uri.parse('${ApiConfig.aiOwnerInboxThreadsUrl}$threadId/'),
          headers: await _authService.getAuthHeaders(),
        )
        .timeout(ApiConfig.timeout);

    if (response.statusCode != 200) {
      throw Exception('Failed to load inbox thread: ${response.body}');
    }

    return AiOwnerInboxThread.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  Future<AiOwnerInboxMessage> sendOwnerInboxMessage(
    int threadId, {
    required String body,
  }) async {
    final response = await http
        .post(
          Uri.parse('${ApiConfig.aiOwnerInboxThreadsUrl}$threadId/messages/'),
          headers: await _authService.getAuthHeaders(),
          body: jsonEncode({'body': body}),
        )
        .timeout(ApiConfig.timeout);

    if (response.statusCode != 201) {
      throw Exception('Failed to send inbox message: ${response.body}');
    }

    return AiOwnerInboxMessage.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  Future<AiOwnerInboxThread> updateOwnerInboxThread(
    int threadId, {
    String? status,
    int? assignedOwnerUserId,
    bool includeAssignedOwner = false,
  }) async {
    final payload = <String, dynamic>{};
    if (status != null) {
      payload['status'] = status;
    }
    if (includeAssignedOwner) {
      payload['assigned_owner_user_id'] = assignedOwnerUserId;
    }

    final response = await http
        .patch(
          Uri.parse('${ApiConfig.aiOwnerInboxThreadsUrl}$threadId/manage/'),
          headers: await _authService.getAuthHeaders(),
          body: jsonEncode(payload),
        )
        .timeout(ApiConfig.timeout);

    if (response.statusCode != 200) {
      throw Exception('Failed to update inbox thread: ${response.body}');
    }

    return AiOwnerInboxThread.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  Future<List<IncidentTimelineEvent>> fetchIncidentTimeline(
      int incidentId) async {
    final response = await http
        .get(
          Uri.parse('${ApiConfig.incidentsUrl}$incidentId/timeline/'),
          headers: await _authService.getAuthHeaders(),
        )
        .timeout(ApiConfig.timeout);

    if (response.statusCode != 200) {
      throw Exception('Failed to load incident timeline: ${response.body}');
    }

    final payload = jsonDecode(response.body) as Map<String, dynamic>;
    final events = (payload['events'] ?? []) as List<dynamic>;
    return events
        .map((item) =>
            IncidentTimelineEvent.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<List<IncidentJournalEntry>> fetchIncidentJournal(
      int incidentId) async {
    final response = await http
        .get(
          Uri.parse('${ApiConfig.incidentsUrl}$incidentId/journal/'),
          headers: await _authService.getAuthHeaders(),
        )
        .timeout(ApiConfig.timeout);

    if (response.statusCode != 200) {
      throw Exception('Failed to load incident journal: ${response.body}');
    }

    final data = jsonDecode(response.body) as List<dynamic>;
    return data
        .map((item) =>
            IncidentJournalEntry.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<IncidentJournalEntry> addIncidentJournalEntry(
    int incidentId, {
    required String note,
    required String riskLevel,
    List<String> tags = const [],
  }) async {
    final response = await http
        .post(
          Uri.parse('${ApiConfig.incidentsUrl}$incidentId/journal/'),
          headers: await _authService.getAuthHeaders(),
          body: jsonEncode({
            'note': note,
            'risk_level': riskLevel,
            'tags': tags,
          }),
        )
        .timeout(ApiConfig.timeout);

    if (response.statusCode != 201) {
      throw Exception('Failed to add journal entry: ${response.body}');
    }

    return IncidentJournalEntry.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }
}
