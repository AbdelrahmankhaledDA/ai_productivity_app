// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'task_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class TaskModelAdapter extends TypeAdapter<TaskModel> {
  @override
  final typeId = 2;

  @override
  TaskModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return TaskModel(
      id: fields[0] as String,
      title: fields[1] as String,
      description: fields[2] as String,
      category: fields[3] as String,
      priority: fields[4] as TaskPriorityHive,
      isCompleted: fields[6] as bool,
      isSynced: fields[7] as bool,
      updatedAt: fields[8] as DateTime,
      dueDate: fields[5] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, TaskModel obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.description)
      ..writeByte(3)
      ..write(obj.category)
      ..writeByte(4)
      ..write(obj.priority)
      ..writeByte(5)
      ..write(obj.dueDate)
      ..writeByte(6)
      ..write(obj.isCompleted)
      ..writeByte(7)
      ..write(obj.isSynced)
      ..writeByte(8)
      ..write(obj.updatedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TaskModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class TaskPriorityHiveAdapter extends TypeAdapter<TaskPriorityHive> {
  @override
  final typeId = 1;

  @override
  TaskPriorityHive read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return TaskPriorityHive.low;
      case 1:
        return TaskPriorityHive.medium;
      case 2:
        return TaskPriorityHive.high;
      default:
        return TaskPriorityHive.low;
    }
  }

  @override
  void write(BinaryWriter writer, TaskPriorityHive obj) {
    switch (obj) {
      case TaskPriorityHive.low:
        writer.writeByte(0);
      case TaskPriorityHive.medium:
        writer.writeByte(1);
      case TaskPriorityHive.high:
        writer.writeByte(2);
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TaskPriorityHiveAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
