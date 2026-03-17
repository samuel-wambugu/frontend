class SafeCheckIn {
  const SafeCheckIn({
    required this.id,
    required this.title,
    required this.note,
    required this.scheduledFor,
    required this.graceMinutes,
    required this.status,
    required this.locationSnapshot,
    required this.destination,
    required this.completedAt,
    required this.missedAt,
    required this.escalatedAlertId,
  });

  final int id;
  final String title;
  final String note;
  final DateTime scheduledFor;
  final int graceMinutes;
  final String status;
  final Map<String, dynamic>? locationSnapshot;
  final String destination;
  final DateTime? completedAt;
  final DateTime? missedAt;
  final int? escalatedAlertId;

  bool get isScheduled => status == 'scheduled';

  factory SafeCheckIn.fromJson(Map<String, dynamic> json) {
    return SafeCheckIn(
      id: json['id'] as int,
      title: (json['title'] ?? '').toString(),
      note: (json['note'] ?? '').toString(),
      scheduledFor: DateTime.parse(json['scheduled_for'] as String),
      graceMinutes: (json['grace_minutes'] ?? 10) as int,
      status: (json['status'] ?? 'scheduled').toString(),
      locationSnapshot: json['location_snapshot'] as Map<String, dynamic>?,
      destination: (json['destination'] ?? '').toString(),
      completedAt: json['completed_at'] != null
          ? DateTime.parse(json['completed_at'] as String)
          : null,
      missedAt: json['missed_at'] != null
          ? DateTime.parse(json['missed_at'] as String)
          : null,
      escalatedAlertId: json['escalated_alert'] as int?,
    );
  }
}
