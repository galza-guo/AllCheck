class ChecklistRun {
  ChecklistRun({
    required Set<String> checkedItemIds,
    required this.updatedAt,
    this.completedAt,
  }) : checkedItemIds = Set<String>.from(checkedItemIds);

  final Set<String> checkedItemIds;
  final DateTime updatedAt;
  final DateTime? completedAt;

  ChecklistRun copyWith({
    Set<String>? checkedItemIds,
    DateTime? updatedAt,
    DateTime? completedAt,
    bool clearCompletedAt = false,
  }) {
    return ChecklistRun(
      checkedItemIds: checkedItemIds ?? this.checkedItemIds,
      updatedAt: updatedAt ?? this.updatedAt,
      completedAt: clearCompletedAt ? null : completedAt ?? this.completedAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'checkedItemIds': checkedItemIds.toList(),
    'updatedAt': updatedAt.toIso8601String(),
    'completedAt': completedAt?.toIso8601String(),
  };

  factory ChecklistRun.fromJson(Map<String, dynamic> json) {
    return ChecklistRun(
      checkedItemIds: Set<String>.from(json['checkedItemIds'] as List<dynamic>),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      completedAt: json['completedAt'] == null
          ? null
          : DateTime.parse(json['completedAt'] as String),
    );
  }
}
