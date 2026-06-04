class NoteEntity {
  const NoteEntity({
    required this.id,
    required this.title,
    required this.content,
    required this.isSynced,
    required this.updatedAt,
  });

  final String id;
  final String title;
  final String content;
  final bool isSynced;
  final DateTime updatedAt;

  NoteEntity copyWith({
    String? id,
    String? title,
    String? content,
    bool? isSynced,
    DateTime? updatedAt,
  }) {
    return NoteEntity(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      isSynced: isSynced ?? this.isSynced,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
