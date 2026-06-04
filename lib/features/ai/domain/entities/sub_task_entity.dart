class SubTaskEntity {
  const SubTaskEntity({
    required this.title,
    required this.estimatedMinutes,
    required this.sequenceOrder,
  });

  final String title;
  final int estimatedMinutes;
  final int sequenceOrder;

  SubTaskEntity copyWith({
    String? title,
    int? estimatedMinutes,
    int? sequenceOrder,
  }) {
    return SubTaskEntity(
      title: title ?? this.title,
      estimatedMinutes: estimatedMinutes ?? this.estimatedMinutes,
      sequenceOrder: sequenceOrder ?? this.sequenceOrder,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SubTaskEntity &&
          runtimeType == other.runtimeType &&
          title == other.title &&
          estimatedMinutes == other.estimatedMinutes &&
          sequenceOrder == other.sequenceOrder;

  @override
  int get hashCode =>
      title.hashCode ^ estimatedMinutes.hashCode ^ sequenceOrder.hashCode;

  @override
  String toString() =>
      'SubTaskEntity(title: $title, estimatedMinutes: $estimatedMinutes, sequenceOrder: $sequenceOrder)';
}
