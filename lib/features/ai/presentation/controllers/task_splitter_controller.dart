import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/utils/custom_exceptions.dart';
import '../../domain/entities/sub_task_entity.dart';
import '../providers/ai_providers.dart';

part 'task_splitter_controller.g.dart';

@riverpod
class TaskSplitterNotifier extends _$TaskSplitterNotifier {
  @override
  AsyncValue<List<SubTaskEntity>> build() => const AsyncData([]);

  Future<void> split({
    required String taskTitle,
    required String taskDescription,
  }) async {
    state = const AsyncLoading();
    try {
      final useCase = ref.read(splitTaskUseCaseProvider);
      final results = await useCase(
        taskTitle: taskTitle,
        taskDescription: taskDescription,
      );
      state = AsyncData(results);
    } on AiException catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
    }
  }

  void reset() {
    state = const AsyncData([]);
  }
}
