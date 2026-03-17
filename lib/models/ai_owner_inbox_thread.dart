import 'ai_owner_inbox_message.dart';

class AiOwnerInboxThread {
  const AiOwnerInboxThread({
    required this.id,
    required this.requesterId,
    required this.requesterUsername,
    required this.assignedOwnerId,
    required this.assignedOwnerUsername,
    required this.subject,
    required this.status,
    required this.lastMessageAt,
    required this.latestMessagePreview,
    required this.latestSenderRole,
    required this.messageCount,
    required this.unreadCount,
    required this.createdAt,
    required this.updatedAt,
    this.messages = const [],
    this.availableOwnerOptions = const [],
  });

  final int id;
  final int requesterId;
  final String requesterUsername;
  final int? assignedOwnerId;
  final String assignedOwnerUsername;
  final String subject;
  final String status;
  final DateTime lastMessageAt;
  final String latestMessagePreview;
  final String latestSenderRole;
  final int messageCount;
  final int unreadCount;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<AiOwnerInboxMessage> messages;
  final List<AiOwnerOption> availableOwnerOptions;

  bool get isOpen => status == 'open';

  factory AiOwnerInboxThread.fromJson(Map<String, dynamic> json) {
    return AiOwnerInboxThread(
      id: (json['id'] ?? 0) as int,
      requesterId: (json['requester'] ?? 0) as int,
      requesterUsername: (json['requester_username'] ?? '').toString(),
      assignedOwnerId: json['assigned_owner'] as int?,
      assignedOwnerUsername: (json['assigned_owner_username'] ?? '').toString(),
      subject: (json['subject'] ?? '').toString(),
      status: (json['status'] ?? 'open').toString(),
      lastMessageAt: DateTime.parse(json['last_message_at'] as String),
      latestMessagePreview: (json['latest_message_preview'] ?? '').toString(),
      latestSenderRole: (json['latest_sender_role'] ?? '').toString(),
      messageCount: (json['message_count'] ?? 0) as int,
      unreadCount: (json['unread_count'] ?? 0) as int,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      messages: ((json['messages'] ?? []) as List<dynamic>)
          .map((item) =>
              AiOwnerInboxMessage.fromJson(item as Map<String, dynamic>))
          .toList(),
      availableOwnerOptions: ((json['available_owner_options'] ?? [])
              as List<dynamic>)
          .map((item) => AiOwnerOption.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }
}

class AiOwnerOption {
  const AiOwnerOption({
    required this.id,
    required this.username,
  });

  final int id;
  final String username;

  factory AiOwnerOption.fromJson(Map<String, dynamic> json) {
    return AiOwnerOption(
      id: (json['id'] ?? 0) as int,
      username: (json['username'] ?? '').toString(),
    );
  }
}
