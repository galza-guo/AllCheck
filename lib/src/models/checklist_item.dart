class ChecklistItem {
  const ChecklistItem({
    required this.id,
    required this.label,
  });

  final String id;
  final String label;

  ChecklistItem copyWith({
    String? id,
    String? label,
  }) {
    return ChecklistItem(
      id: id ?? this.id,
      label: label ?? this.label,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label,
      };

  factory ChecklistItem.fromJson(Map<String, dynamic> json) {
    return ChecklistItem(
      id: json['id'] as String,
      label: json['label'] as String,
    );
  }
}
