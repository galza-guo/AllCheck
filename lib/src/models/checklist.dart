import 'checklist_item.dart';
import 'checklist_run.dart';

class Checklist {
  Checklist({
    required this.id,
    required this.title,
    required this.actionLabel,
    required List<ChecklistItem> items,
    required this.run,
  }) : items = List<ChecklistItem>.unmodifiable(items);

  final String id;
  final String title;
  final String actionLabel;
  final List<ChecklistItem> items;
  final ChecklistRun run;

  int get checkedCount => run.checkedItemIds.length;

  bool get isReady => items.isNotEmpty && checkedCount == items.length;

  Checklist copyWith({
    String? id,
    String? title,
    String? actionLabel,
    List<ChecklistItem>? items,
    ChecklistRun? run,
  }) {
    return Checklist(
      id: id ?? this.id,
      title: title ?? this.title,
      actionLabel: actionLabel ?? this.actionLabel,
      items: items ?? this.items,
      run: run ?? this.run,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'actionLabel': actionLabel,
        'items': items.map((item) => item.toJson()).toList(),
        'run': run.toJson(),
      };

  factory Checklist.fromJson(Map<String, dynamic> json) {
    return Checklist(
      id: json['id'] as String,
      title: json['title'] as String,
      actionLabel: json['actionLabel'] as String,
      items: (json['items'] as List<dynamic>)
          .map((item) => ChecklistItem.fromJson(item as Map<String, dynamic>))
          .toList(),
      run: ChecklistRun.fromJson(json['run'] as Map<String, dynamic>),
    );
  }
}
