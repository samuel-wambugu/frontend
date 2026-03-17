class IncidentJournalEntry {
  const IncidentJournalEntry({
    required this.id,
    required this.authorUsername,
    required this.note,
    required this.riskLevel,
    required this.tags,
    required this.createdAt,
  });

  final int id;
  final String authorUsername;
  final String note;
  final String riskLevel;
  final List<String> tags;
  final DateTime createdAt;

  factory IncidentJournalEntry.fromJson(Map<String, dynamic> json) {
    return IncidentJournalEntry(
      id: json['id'] as int,
      authorUsername: (json['author_username'] ?? '').toString(),
      note: (json['note'] ?? '').toString(),
      riskLevel: (json['risk_level'] ?? 'medium').toString(),
      tags: ((json['tags'] ?? []) as List<dynamic>)
          .map((item) => item.toString())
          .toList(),
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
}
