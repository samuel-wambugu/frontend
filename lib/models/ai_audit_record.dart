class AiAuditRecord {
  final int id;
  final int? incidentId;
  final String provider;
  final String endpointName;
  final bool success;
  final String? urgency;
  final int? riskScore;
  final List<String> recommendedActions;
  final DateTime createdAt;

  const AiAuditRecord({
    required this.id,
    required this.incidentId,
    required this.provider,
    required this.endpointName,
    required this.success,
    required this.urgency,
    required this.riskScore,
    required this.recommendedActions,
    required this.createdAt,
  });

  factory AiAuditRecord.fromJson(Map<String, dynamic> json) {
    return AiAuditRecord(
      id: json['id'] as int,
      incidentId: json['incident_id'] as int?,
      provider: (json['provider'] ?? 'unknown').toString(),
      endpointName: (json['endpoint_name'] ?? '').toString(),
      success: (json['success'] ?? false) as bool,
      urgency: json['urgency']?.toString(),
      riskScore: json['risk_score'] as int?,
      recommendedActions: ((json['recommended_actions'] ?? []) as List<dynamic>)
          .map((item) => item.toString())
          .toList(),
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
}
