class Incident {
  final int? id;
  final String title;
  final String description;
  final DateTime incidentDate;
  final Map<String, dynamic>? location;
  final String? locationDescription;
  final String status;
  final int severity;
  final bool isAnonymous;
  final bool isPublic;
  final DateTime? createdAt;
  final int? voiceRecordingId;
  final int? alertId;

  Incident({
    this.id,
    required this.title,
    required this.description,
    required this.incidentDate,
    this.location,
    this.locationDescription,
    this.status = 'reported',
    this.severity = 3,
    this.isAnonymous = false,
    this.isPublic = false,
    this.createdAt,
    this.voiceRecordingId,
    this.alertId,
  });

  factory Incident.fromJson(Map<String, dynamic> json) {
    DateTime parseDate(dynamic value, {DateTime? fallback}) {
      if (value is String && value.isNotEmpty) {
        try {
          return DateTime.parse(value);
        } catch (_) {
          // Fall through to fallback.
        }
      }
      return fallback ?? DateTime.now().toUtc();
    }

    return Incident(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      incidentDate: parseDate(
        json['incident_date'],
        fallback: parseDate(json['created_at']),
      ),
      location: json['location'],
      locationDescription: json['location_description'],
      status: (json['status'] ?? 'reported').toString(),
      severity: json['severity'] is int
          ? json['severity'] as int
          : int.tryParse('${json['severity']}') ?? 3,
      isAnonymous: json['is_anonymous'] ?? false,
      isPublic: json['is_public'] ?? false,
      createdAt:
          json['created_at'] != null ? parseDate(json['created_at']) : null,
      voiceRecordingId: json['voice_recording'] as int?,
      alertId: json['alert'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'title': title,
      'description': description,
      'incident_date': incidentDate.toIso8601String(),
      if (location != null) 'location': location,
      if (locationDescription != null)
        'location_description': locationDescription,
      'severity': severity,
      'is_anonymous': isAnonymous,
      'is_public': isPublic,
      if (voiceRecordingId != null) 'voice_recording': voiceRecordingId,
      if (alertId != null) 'alert': alertId,
    };
  }
}
