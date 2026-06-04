import '../../domain/entities/chat_message.dart';

class ChatMessageModel {
  const ChatMessageModel({
    required this.id,
    required this.role,
    required this.content,
    required this.createdAt,
  });

  final String id;
  final String role;
  final String content;
  final DateTime createdAt;

  ChatMessage toEntity() => ChatMessage(
        id: id,
        role: ChatRole.values.byName(role),
        content: content,
        createdAt: createdAt,
      );
}
