import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/utils/custom_exceptions.dart';
import '../../domain/entities/ai_provider_enum.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/repositories/ai_repository.dart';
import '../providers/ai_providers.dart';

part 'ai_chat_controller.g.dart';

@riverpod
class AiChatNotifier extends _$AiChatNotifier {
  static const _uuid = Uuid();
  AiRepository get _repository => ref.read(aiRepositoryProvider);

  AiProvider get _activeProvider => ref.read(activeAiProviderProvider);

  @override
  List<ChatMessage> build() => [];

  Future<void> sendMessage(String content) async {
    final trimmedContent = content.trim();
    if (trimmedContent.isEmpty) return;

    final userMessage = ChatMessage(
      id: _uuid.v4(),
      role: ChatRole.user,
      content: trimmedContent,
      createdAt: DateTime.now(),
    );

    final history = state
        .where((m) => m.id != '__typing__' && m.role != ChatRole.system)
        .map(
          (m) => {
            'role': m.role == ChatRole.user ? 'user' : 'assistant',
            'content': m.content,
          },
        )
        .toList();

    final typingPlaceholder = ChatMessage(
      id: '__typing__',
      role: ChatRole.assistant,
      content: '',
      createdAt: DateTime.now(),
    );

    state = [...state, userMessage, typingPlaceholder];

    try {
      final reply = await _repository.chat(
        history,
        trimmedContent,
        provider: _activeProvider,
      );

      final assistantMessage = ChatMessage(
        id: _uuid.v4(),
        role: ChatRole.assistant,
        content: reply,
        createdAt: DateTime.now(),
      );

      state = [...state.where((m) => m.id != '__typing__'), assistantMessage];
    } on AiException catch (error) {
      _removeTypingAndAddError('Something went wrong: ${error.message}');
    } catch (error) {
      _removeTypingAndAddError(
        'An unexpected error occurred. Please try again.',
      );
    }
  }

  void clearHistory() {
    state = [];
  }

  void _removeTypingAndAddError(String message) {
    final errorMessage = ChatMessage(
      id: _uuid.v4(),
      role: ChatRole.assistant,
      content: message,
      createdAt: DateTime.now(),
    );

    state = [...state.where((m) => m.id != '__typing__'), errorMessage];
  }
}
