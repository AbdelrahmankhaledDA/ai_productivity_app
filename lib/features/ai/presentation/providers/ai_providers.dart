import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../data/datasources/gemini_datasource.dart';
import '../../data/datasources/openai_datasource.dart';
import '../../data/repositories/ai_repository_impl.dart';
import '../../domain/entities/ai_provider_enum.dart';
import '../../domain/repositories/ai_repository.dart';
import '../../domain/usecases/send_chat_message_usecase.dart';
import '../../domain/usecases/split_task_usecase.dart';

part 'ai_providers.g.dart';

@Riverpod(keepAlive: true)
class ActiveAiProviderNotifier extends _$ActiveAiProviderNotifier {
  @override
  AiProvider build() => AiProvider.gemini;

  void switchTo(AiProvider provider) {
    state = provider;
  }

  void toggle() {
    state = switch (state) {
      AiProvider.gemini => AiProvider.openai,
      AiProvider.openai => AiProvider.gemini,
    };
  }
}

@Riverpod(keepAlive: true)
AiRepository aiRepository(Ref ref) {
  final activeProvider = ref.watch(activeAiProviderProvider);
  return AiRepositoryImpl(
    geminiDataSource: GeminiDataSource(),
    openAiDataSource: OpenAiDataSource(),
    defaultProvider: activeProvider,
  );
}

@riverpod
SendChatMessageUseCase sendChatMessageUseCase(Ref ref) {
  return SendChatMessageUseCase(ref.watch(aiRepositoryProvider));
}

@riverpod
SplitTaskUseCase splitTaskUseCase(Ref ref) {
  return SplitTaskUseCase(ref.watch(aiRepositoryProvider));
}
