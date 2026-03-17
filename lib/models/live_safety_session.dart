class LiveSafetySession {
  const LiveSafetySession({
    required this.id,
    required this.title,
    required this.note,
    required this.destination,
    required this.checkInIntervalMinutes,
    required this.startedAt,
    required this.expiresAt,
    required this.lastPingAt,
    required this.currentLocation,
    required this.status,
    required this.completedAt,
    required this.escalatedAlertId,
    required this.trustedContactIds,
  });

  final int id;
  final String title;
  final String note;
  final String destination;
  final int checkInIntervalMinutes;
  final DateTime startedAt;
  final DateTime expiresAt;
  final DateTime? lastPingAt;
  final Map<String, dynamic>? currentLocation;
  final String status;
  final DateTime? completedAt;
  final int? escalatedAlertId;
  final List<int> trustedContactIds;

  bool get isActive => status == 'active';

  factory LiveSafetySession.fromJson(Map<String, dynamic> json) {
    return LiveSafetySession(
      id: json['id'] as int,
      title: (json['title'] ?? '').toString(),
      note: (json['note'] ?? '').toString(),
      destination: (json['destination'] ?? '').toString(),
      checkInIntervalMinutes: (json['check_in_interval_minutes'] ?? 15) as int,
      startedAt: DateTime.parse(json['started_at'] as String),
      expiresAt: DateTime.parse(json['expires_at'] as String),
      lastPingAt: json['last_ping_at'] != null
          ? DateTime.parse(json['last_ping_at'] as String)
          : null,
      currentLocation: json['current_location'] as Map<String, dynamic>?,
      status: (json['status'] ?? 'active').toString(),
      completedAt: json['completed_at'] != null
          ? DateTime.parse(json['completed_at'] as String)
          : null,
      escalatedAlertId: json['escalated_alert'] as int?,
      trustedContactIds: ((json['trusted_contact_ids'] ?? []) as List<dynamic>)
          .map((item) => item as int)
          .toList(),
    );
  }
}
