import 'package:uuid/uuid.dart';

import '../../../../core/utils/custom_exceptions.dart';
import '../../domain/entities/ai_provider_enum.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/repositories/ai_repository.dart';
import '../datasources/ai_remote_datasource.dart';

class AiRepositoryImpl implements AiRepository {
  const AiRepositoryImpl({
    required AiRemoteDataSource geminiDataSource,
    required AiRemoteDataSource openAiDataSource,
    this._defaultProvider = AiProvider.gemini,
  }) : _gemini = geminiDataSource,
       _openAi = openAiDataSource;

  final AiRemoteDataSource _gemini;
  final AiRemoteDataSource _openAi;
  final AiProvider _defaultProvider;

  AiRemoteDataSource _resolve(AiProvider provider) {
    return switch (provider) {
      AiProvider.gemini => _gemini,
      AiProvider.openai => _openAi,
    };
  }

  @override
  Stream<ChatMessage> sendMessage({
    required String sessionId,
    required String prompt,
  }) async* {
    try {
      final text = await _resolve(_defaultProvider).generateText(prompt);
      yield ChatMessage(
        id: const Uuid().v4(),
        role: ChatRole.assistant,
        content: text,
        createdAt: DateTime.now(),
      );
    } on AiException {
      rethrow;
    } catch (error) {
      throw AiException(
        message: 'Failed to stream AI message',
        provider: _defaultProvider.name,
        cause: error,
      );
    }
  }

  @override
  Future<String> generateText(
    String prompt, {
    AiProvider provider = AiProvider.gemini,
  }) async {
    try {
      return await _resolve(provider).generateText(prompt);
    } on AiException {
      rethrow;
    } on NetworkException {
      rethrow;
    } catch (error) {
      throw AiException(
        message: 'Failed to generate text',
        provider: provider.name,
        cause: error,
      );
    }
  }

  @override
  Future<String> chat(
    List<Map<String, String>> history,
    String message, {
    AiProvider provider = AiProvider.gemini,
  }) async {
    try {
      return await _resolve(provider).chat(history, message);
    } on AiException {
      rethrow;
    } on NetworkException {
      rethrow;
    } catch (error) {
      throw AiException(
        message: 'Failed to complete chat turn',
        provider: provider.name,
        cause: error,
      );
    }
  }
}
