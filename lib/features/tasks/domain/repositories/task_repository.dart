import '../entities/task_entity.dart';

abstract class TaskRepository {
  Future<List<TaskEntity>> getTasks();

  Stream<List<TaskEntity>> watchTasks();

  Future<TaskEntity> saveTask(TaskEntity task);

  Future<void> deleteTask(String id);

  Future<List<TaskEntity>> getUnsyncedTasks();
}
