class AiOwnerInboxMessage {
  const AiOwnerInboxMessage({
    required this.id,
    required this.senderId,
    required this.senderUsername,
    required this.senderRole,
    required this.body,
    required this.createdAt,
  });

  final int id;
  final int? senderId;
  final String senderUsername;
  final String senderRole;
  final String body;
  final DateTime createdAt;

  bool get isOwnerReply => senderRole == 'owner';

  factory AiOwnerInboxMessage.fromJson(Map<String, dynamic> json) {
    return AiOwnerInboxMessage(
      id: (json['id'] ?? 0) as int,
      senderId: json['sender'] as int?,
      senderUsername: (json['sender_username'] ?? '').toString(),
      senderRole: (json['sender_role'] ?? 'user').toString(),
      body: (json['body'] ?? '').toString(),
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
}
