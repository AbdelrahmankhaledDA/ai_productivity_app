import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/database/sync_queue.dart';
import '../../../../core/utils/custom_exceptions.dart';
import '../../../../core/utils/injection.dart';
import '../../data/providers/task_repository_provider.dart';
import '../../domain/entities/task_entity.dart';
import '../../domain/repositories/task_repository.dart';

part 'tasks_controller.g.dart';

@riverpod
class TasksNotifier extends _$TasksNotifier {
  TaskRepository get _repository => ref.read(taskRepositoryProvider);
  SyncQueue get _syncQueue => sl<SyncQueue>();

  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<void> createNewTask({
    required String title,
    required String description,
    required String category,
    required TaskPriority priority,
    DateTime? dueDate,
  }) async {
    state = const AsyncLoading();
    try {
      final task = TaskEntity(
        id: const Uuid().v4(),
        title: title,
        description: description,
        category: category,
        priority: priority,
        isCompleted: false,
        isSynced: false,
        updatedAt: DateTime.now(),
        dueDate: dueDate,
      );
      await _repository.saveTask(task);
      await _syncQueue.enqueue(
        key: task.id,
        operation: 'upsert',
        table: AppStrings.tasksSupabaseTable,
        payload: {
          'id': task.id,
          'title': task.title,
          'description': task.description,
          'category': task.category,
          'priority': task.priority.name,
          'is_completed': task.isCompleted,
          'due_date': task.dueDate?.toIso8601String(),
          'updated_at': task.updatedAt.toIso8601String(),
        },
      );
      state = const AsyncData(null);
    } on DatabaseException catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
    }
  }

  Future<void> toggleTaskCompletion(TaskEntity task) async {
    try {
      final updated = task.copyWith(
        isCompleted: !task.isCompleted,
        isSynced: false,
        updatedAt: DateTime.now(),
      );
      await _repository.saveTask(updated);
      await _syncQueue.enqueue(
        key: updated.id,
        operation: 'upsert',
        table: AppStrings.tasksSupabaseTable,
        payload: {
          'id': updated.id,
          'is_completed': updated.isCompleted,
          'updated_at': updated.updatedAt.toIso8601String(),
        },
      );
    } on DatabaseException catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
    }
  }

  Future<void> removeTask(String taskId) async {
    try {
      await _repository.deleteTask(taskId);
      await _syncQueue.enqueue(
        key: taskId,
        operation: 'delete',
        table: AppStrings.tasksSupabaseTable,
        payload: {'id': taskId},
      );
    } on DatabaseException catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
    }
  }
}
