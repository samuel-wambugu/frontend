class IncidentTimelineEvent {
  const IncidentTimelineEvent({
    required this.timestamp,
    required this.type,
    required this.title,
    required this.details,
    required this.riskLevel,
    required this.actor,
    required this.tags,
  });

  final DateTime timestamp;
  final String type;
  final String title;
  final String details;
  final String riskLevel;
  final String actor;
  final List<String> tags;

  factory IncidentTimelineEvent.fromJson(Map<String, dynamic> json) {
    return IncidentTimelineEvent(
      timestamp: DateTime.parse(json['timestamp'] as String),
      type: (json['type'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      details: (json['details'] ?? '').toString(),
      riskLevel: (json['risk_level'] ?? 'medium').toString(),
      actor: (json['actor'] ?? '').toString(),
      tags: ((json['tags'] ?? []) as List<dynamic>)
          .map((item) => item.toString())
          .toList(),
    );
  }
}
