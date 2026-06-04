import '../../domain/entities/sub_task_entity.dart';

class SubTaskModel extends SubTaskEntity {
  const SubTaskModel({
    required super.title,
    required super.estimatedMinutes,
    required super.sequenceOrder,
  });

  factory SubTaskModel.fromJson(Map<String, dynamic> json) {
    final title = json['title'];
    final estimatedMinutes = json['estimatedMinutes'];
    final sequenceOrder = json['sequenceOrder'];

    if (title is! String || title.trim().isEmpty) {
      throw FormatException(
        'SubTaskModel.fromJson: missing or invalid "title" field',
        json,
      );
    }

    return SubTaskModel(
      title: title.trim(),
      estimatedMinutes: _parseInt(estimatedMinutes, 'estimatedMinutes'),
      sequenceOrder: _parseInt(sequenceOrder, 'sequenceOrder'),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'estimatedMinutes': estimatedMinutes,
      'sequenceOrder': sequenceOrder,
    };
  }

  SubTaskModel copyWithModel({
    String? title,
    int? estimatedMinutes,
    int? sequenceOrder,
  }) {
    return SubTaskModel(
      title: title ?? this.title,
      estimatedMinutes: estimatedMinutes ?? this.estimatedMinutes,
      sequenceOrder: sequenceOrder ?? this.sequenceOrder,
    );
  }

  static int _parseInt(Object? value, String fieldName) {
    if (value is int) return value;
    if (value is double) return value.round();
    if (value is String) {
      final parsed = int.tryParse(value);
      if (parsed != null) return parsed;
    }
    throw FormatException(
      'SubTaskModel.fromJson: "$fieldName" must be an integer, got ${value.runtimeType}',
    );
  }
}
