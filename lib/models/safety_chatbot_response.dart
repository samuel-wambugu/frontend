class SafetyChatbotResponse {
  final String reply;
  final String language;
  final List<String> matchedIntents;
  final List<String> tips;
  final List<String> immediateSteps;
  final bool locationAcknowledged;
  final bool escalateToEmergency;
  final String disclaimer;
  final List<String> quickReplies;
  final String hotlineNumber;
  final String emergencyActionLabel;
  final String incidentActionLabel;
  final String hotlineActionLabel;

  const SafetyChatbotResponse({
    required this.reply,
    required this.language,
    required this.matchedIntents,
    required this.tips,
    required this.immediateSteps,
    required this.locationAcknowledged,
    required this.escalateToEmergency,
    required this.disclaimer,
    required this.quickReplies,
    required this.hotlineNumber,
    required this.emergencyActionLabel,
    required this.incidentActionLabel,
    required this.hotlineActionLabel,
  });

  factory SafetyChatbotResponse.fromJson(Map<String, dynamic> json) {
    final labels =
        (json['action_labels'] ?? <String, dynamic>{}) as Map<String, dynamic>;
    return SafetyChatbotResponse(
      reply: (json['reply'] ?? '').toString(),
      language: (json['language'] ?? 'en').toString(),
      matchedIntents: ((json['matched_intents'] ?? []) as List<dynamic>)
          .map((item) => item.toString())
          .toList(),
      tips: ((json['tips'] ?? []) as List<dynamic>)
          .map((item) => item.toString())
          .toList(),
      immediateSteps: ((json['immediate_steps'] ?? []) as List<dynamic>)
          .map((item) => item.toString())
          .toList(),
      locationAcknowledged: (json['location_acknowledged'] ?? false) as bool,
      escalateToEmergency: (json['escalate_to_emergency'] ?? false) as bool,
      disclaimer: (json['disclaimer'] ?? '').toString(),
      quickReplies: ((json['quick_replies'] ?? []) as List<dynamic>)
          .map((item) => item.toString())
          .toList(),
      hotlineNumber: (json['hotline_number'] ?? '').toString(),
      emergencyActionLabel:
          (labels['open_emergency'] ?? 'Open Emergency').toString(),
      incidentActionLabel:
          (labels['open_incident_report'] ?? 'Create Incident Report')
              .toString(),
      hotlineActionLabel: (labels['call_hotline'] ?? 'Call Hotline').toString(),
    );
  }
}
