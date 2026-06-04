import '../entities/ai_provider_enum.dart';
import '../entities/chat_message.dart';

abstract class AiRepository {
  Stream<ChatMessage> sendMessage({
    required String sessionId,
    required String prompt,
  });

  Future<String> generateText(
    String prompt, {
    AiProvider provider,
  });

  Future<String> chat(
    List<Map<String, String>> history,
    String message, {
    AiProvider provider,
  });
}
