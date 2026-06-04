import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../data/providers/task_repository_provider.dart';
import '../../domain/entities/task_entity.dart';
import '../../domain/usecases/watch_tasks_usecase.dart';

part 'tasks_providers.g.dart';

@riverpod
WatchTasksUseCase watchTasksUseCase(Ref ref) {
  return WatchTasksUseCase(ref.watch(taskRepositoryProvider));
}

@riverpod
Stream<List<TaskEntity>> tasksStream(Ref ref) {
  return ref.watch(watchTasksUseCaseProvider).call();
}
