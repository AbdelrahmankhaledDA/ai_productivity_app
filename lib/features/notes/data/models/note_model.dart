import 'package:hive_ce/hive_ce.dart';

import '../../domain/entities/note_entity.dart';

part 'note_model.g.dart';

@HiveType(typeId: 3)
class NoteModel {
  NoteModel({
    required this.id,
    required this.title,
    required this.content,
    required this.isSynced,
    required this.updatedAt,
  });

  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String content;

  @HiveField(3)
  final bool isSynced;

  @HiveField(4)
  final DateTime updatedAt;

  factory NoteModel.fromJson(Map<String, dynamic> json) {
    return NoteModel(
      id: json['id'] as String,
      title: json['title'] as String,
      content: json['content'] as String? ?? '',
      isSynced: json['is_synced'] as bool? ?? false,
      updatedAt:
          DateTime.tryParse(json['updated_at'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'is_synced': isSynced,
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  NoteEntity toEntity() {
    return NoteEntity(
      id: id,
      title: title,
      content: content,
      isSynced: isSynced,
      updatedAt: updatedAt,
    );
  }

  factory NoteModel.fromEntity(NoteEntity entity) {
    return NoteModel(
      id: entity.id,
      title: entity.title,
      content: entity.content,
      isSynced: entity.isSynced,
      updatedAt: entity.updatedAt,
    );
  }
}
