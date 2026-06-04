import 'package:hive_ce/hive_ce.dart';

import '../../domain/entities/task_entity.dart';

part 'task_model.g.dart';

@HiveType(typeId: 1)
enum TaskPriorityHive {
  @HiveField(0)
  low,
  @HiveField(1)
  medium,
  @HiveField(2)
  high,
}

@HiveType(typeId: 2)
class TaskModel {
  TaskModel({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.priority,
    required this.isCompleted,
    required this.isSynced,
    required this.updatedAt,
    this.dueDate,
  });

  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String description;

  @HiveField(3)
  final String category;

  @HiveField(4)
  final TaskPriorityHive priority;

  @HiveField(5)
  final DateTime? dueDate;

  @HiveField(6)
  final bool isCompleted;

  @HiveField(7)
  final bool isSynced;

  @HiveField(8)
  final DateTime updatedAt;

  factory TaskModel.fromJson(Map<String, dynamic> json) {
    return TaskModel(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String? ?? '',
      category: json['category'] as String? ?? 'general',
      priority: _priorityFromString(json['priority'] as String?),
      dueDate: _dateFromJson(json['due_date']),
      isCompleted: json['is_completed'] as bool? ?? false,
      isSynced: json['is_synced'] as bool? ?? false,
      updatedAt: _dateFromJson(json['updated_at']) ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category,
      'priority': priority.name,
      'due_date': dueDate?.toIso8601String(),
      'is_completed': isCompleted,
      'is_synced': isSynced,
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  TaskEntity toEntity() {
    return TaskEntity(
      id: id,
      title: title,
      description: description,
      category: category,
      priority: _priorityToEntity(priority),
      dueDate: dueDate,
      isCompleted: isCompleted,
      isSynced: isSynced,
      updatedAt: updatedAt,
    );
  }

  factory TaskModel.fromEntity(TaskEntity entity) {
    return TaskModel(
      id: entity.id,
      title: entity.title,
      description: entity.description,
      category: entity.category,
      priority: _priorityFromEntity(entity.priority),
      dueDate: entity.dueDate,
      isCompleted: entity.isCompleted,
      isSynced: entity.isSynced,
      updatedAt: entity.updatedAt,
    );
  }

  static TaskPriorityHive _priorityFromEntity(TaskPriority priority) {
    return switch (priority) {
      TaskPriority.low => TaskPriorityHive.low,
      TaskPriority.medium => TaskPriorityHive.medium,
      TaskPriority.high => TaskPriorityHive.high,
    };
  }

  static TaskPriority _priorityToEntity(TaskPriorityHive priority) {
    return switch (priority) {
      TaskPriorityHive.low => TaskPriority.low,
      TaskPriorityHive.medium => TaskPriority.medium,
      TaskPriorityHive.high => TaskPriority.high,
    };
  }

  static TaskPriorityHive _priorityFromString(String? raw) {
    return switch (raw) {
      'low' => TaskPriorityHive.low,
      'high' => TaskPriorityHive.high,
      _ => TaskPriorityHive.medium,
    };
  }

  static DateTime? _dateFromJson(Object? raw) {
    if (raw is String && raw.isNotEmpty) {
      return DateTime.tryParse(raw);
    }
    return null;
  }
}
