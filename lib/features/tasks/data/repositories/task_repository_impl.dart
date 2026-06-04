import 'dart:async';

import 'package:hive_ce/hive_ce.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/database/hive_service.dart';
import '../../../../core/utils/custom_exceptions.dart';
import '../../domain/entities/task_entity.dart';
import '../../domain/repositories/task_repository.dart';
import '../models/task_model.dart';

class TaskRepositoryImpl implements TaskRepository {
  TaskRepositoryImpl(this._hiveService);

  final HiveService _hiveService;
  final _uuid = const Uuid();
  final _changes = StreamController<List<TaskEntity>>.broadcast();

  @override
  Future<List<TaskEntity>> getTasks() async {
    final models = await _readAllModels();
    return _sortedEntities(models);
  }

  @override
  Stream<List<TaskEntity>> watchTasks() async* {
    yield await getTasks();
    yield* _changes.stream;
  }

  @override
  Future<TaskEntity> saveTask(TaskEntity task) async {
    try {
      final box = await _tasksBox();
      final now = DateTime.now();
      final model = TaskModel.fromEntity(
        task.copyWith(updatedAt: now, isSynced: false),
      );
      await box.put(model.id, model);
      await _emitChanges();
      return model.toEntity();
    } on DatabaseException {
      rethrow;
    } catch (error) {
      throw DatabaseException(
        message: 'Failed to save task',
        boxName: AppStrings.tasksBoxName,
        key: task.id,
        cause: error,
      );
    }
  }

  @override
  Future<void> deleteTask(String id) async {
    try {
      final box = await _tasksBox();
      await box.delete(id);
      await _emitChanges();
    } on DatabaseException {
      rethrow;
    } catch (error) {
      throw DatabaseException(
        message: 'Failed to delete task',
        boxName: AppStrings.tasksBoxName,
        key: id,
        cause: error,
      );
    }
  }

  @override
  Future<List<TaskEntity>> getUnsyncedTasks() async {
    final models = await _readAllModels();
    return models
        .where((task) => !task.isSynced)
        .map((task) => task.toEntity())
        .toList();
  }

  Future<Box<TaskModel>> _tasksBox() {
    return _hiveService.openBox<TaskModel>(AppStrings.tasksBoxName);
  }

  Future<List<TaskModel>> _readAllModels() async {
    final box = await _tasksBox();
    return box.values.toList();
  }

  List<TaskEntity> _sortedEntities(List<TaskModel> models) {
    final entities = models.map((model) => model.toEntity()).toList();
    entities.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return entities;
  }

  Future<void> _emitChanges() async {
    final entities = await getTasks();
    if (!_changes.isClosed) {
      _changes.add(entities);
    }
  }

  TaskEntity createDraft({
    required String title,
    String description = '',
    String category = 'general',
    TaskPriority priority = TaskPriority.medium,
    DateTime? dueDate,
  }) {
    return TaskEntity(
      id: _uuid.v4(),
      title: title.trim(),
      description: description.trim(),
      category: category.trim().isEmpty ? 'general' : category.trim(),
      priority: priority,
      dueDate: dueDate,
      isCompleted: false,
      isSynced: false,
      updatedAt: DateTime.now(),
    );
  }
}
