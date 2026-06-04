import '../entities/chat_message.dart';
import '../repositories/ai_repository.dart';

class SendChatMessageUseCase {
  const SendChatMessageUseCase(this._repository);

  final AiRepository _repository;

  Stream<ChatMessage> call({
    required String sessionId,
    required String prompt,
  }) {
    return _repository.sendMessage(sessionId: sessionId, prompt: prompt);
  }
}
