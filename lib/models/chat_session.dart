class ChatSession {
  final int id;
  final String title;
  final String createdAt;
  final String? updatedAt;
  final int? messageCount;

  const ChatSession({
    required this.id,
    required this.title,
    required this.createdAt,
    this.updatedAt,
    this.messageCount,
  });

  factory ChatSession.fromJson(Map<String, dynamic> j) => ChatSession(
        id: j['id'] as int,
        title: j['title'] ?? 'New Chat',
        createdAt: j['created_at'] ?? '',
        updatedAt: j['updated_at'],
        messageCount: j['message_count'],
      );
}
