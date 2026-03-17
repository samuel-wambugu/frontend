class AiTriageResult {
  final int? auditId;
  final int? riskScore;
  final String urgency;
  final List<String> recommendedActions;

  const AiTriageResult({
    required this.auditId,
    required this.riskScore,
    required this.urgency,
    required this.recommendedActions,
  });

  factory AiTriageResult.fromJson(Map<String, dynamic> json) {
    return AiTriageResult(
      auditId: json['audit_id'] as int?,
      riskScore: json['risk_score'] as int?,
      urgency: (json['urgency'] ?? 'unknown').toString(),
      recommendedActions: ((json['recommended_actions'] ?? []) as List<dynamic>)
          .map((item) => item.toString())
          .toList(),
    );
  }
}
