class ChecklistRun {
  ChecklistRun({
    required Set<String> checkedItemIds,
    required this.updatedAt,
  }) : checkedItemIds = Set<String>.from(checkedItemIds);

  final Set<String> checkedItemIds;
  final DateTime updatedAt;

  ChecklistRun copyWith({
    Set<String>? checkedItemIds,
    DateTime? updatedAt,
  }) {
    return ChecklistRun(
      checkedItemIds: checkedItemIds ?? this.checkedItemIds,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'checkedItemIds': checkedItemIds.toList(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory ChecklistRun.fromJson(Map<String, dynamic> json) {
    return ChecklistRun(
      checkedItemIds: Set<String>.from(json['checkedItemIds'] as List<dynamic>),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }
}
