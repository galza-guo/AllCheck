import 'checklist_item.dart';

/// Until the first change a run follows the template. Once started it owns
/// a snapshot, including additions which may never belong to the template.
class ChecklistRun {
  ChecklistRun({
    String? id,
    required Set<String> checkedItemIds,
    required this.updatedAt,
    DateTime? boundary,
    this.startedAt,
    this.completedAt,
    this.title,
    this.actionLabel,
    List<ChecklistItem>? items,
    Set<String> addedIds = const {},
    Set<String> temporaryIds = const {},
    Map<String, DateTime> changedAt = const {},
  }) : id = id ?? 'run-${updatedAt.microsecondsSinceEpoch}',
       boundary = boundary ?? updatedAt,
       checkedItemIds = Set.unmodifiable(checkedItemIds),
       items = items == null ? null : List.unmodifiable(items),
       addedIds = Set.unmodifiable(addedIds),
       temporaryIds = Set.unmodifiable(temporaryIds),
       changedAt = Map.unmodifiable(changedAt);

  final String id;
  final DateTime updatedAt;
  // A delayed Watch tap must cross neither a reset nor a later change to
  // the same item. Changes to unrelated items are independent.
  final DateTime boundary;
  final Map<String, DateTime> changedAt;
  final DateTime? startedAt;
  final DateTime? completedAt;
  final String? title;
  final String? actionLabel;
  final List<ChecklistItem>? items;
  final Set<String> checkedItemIds;
  final Set<String> addedIds;
  final Set<String> temporaryIds;
  bool get started => items != null || checkedItemIds.isNotEmpty;

  ChecklistRun copyWith({
    String? id,
    Set<String>? checkedItemIds,
    DateTime? updatedAt,
    DateTime? boundary,
    DateTime? startedAt,
    DateTime? completedAt,
    bool clearCompletedAt = false,
    String? title,
    String? actionLabel,
    List<ChecklistItem>? items,
    Set<String>? addedIds,
    Set<String>? temporaryIds,
    Map<String, DateTime>? changedAt,
  }) => ChecklistRun(
    id: id ?? this.id,
    checkedItemIds: checkedItemIds ?? this.checkedItemIds,
    updatedAt: updatedAt ?? this.updatedAt,
    boundary: boundary ?? this.boundary,
    startedAt: startedAt ?? this.startedAt,
    completedAt: clearCompletedAt ? null : completedAt ?? this.completedAt,
    title: title ?? this.title,
    actionLabel: actionLabel ?? this.actionLabel,
    items: items ?? this.items,
    addedIds: addedIds ?? this.addedIds,
    temporaryIds: temporaryIds ?? this.temporaryIds,
    changedAt: changedAt ?? this.changedAt,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'checkedItemIds': checkedItemIds.toList(),
    'updatedAt': updatedAt.toIso8601String(),
    'boundary': boundary.toIso8601String(),
    'changedAt': changedAt.map(
      (key, value) => MapEntry(key, value.toIso8601String()),
    ),
    'startedAt': startedAt?.toIso8601String(),
    'completedAt': completedAt?.toIso8601String(),
    if (items != null) ...{
      'title': title,
      'actionLabel': actionLabel,
      'items': items!.map((item) => item.toJson()).toList(),
      'addedIds': addedIds.toList(),
      'temporaryIds': temporaryIds.toList(),
    },
  };

  factory ChecklistRun.fromJson(Map<String, dynamic> json) {
    DateTime? time(String key) =>
        json[key] == null ? null : DateTime.parse(json[key] as String);
    return ChecklistRun(
      id: json['id'] as String?,
      checkedItemIds: Set<String>.from(json['checkedItemIds'] as List),
      updatedAt: time('updatedAt')!,
      boundary: time('boundary'),
      startedAt: time('startedAt'),
      completedAt: time('completedAt'),
      title: json['title'] as String?,
      actionLabel: json['actionLabel'] as String?,
      items: (json['items'] as List?)
          ?.map((e) => ChecklistItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      addedIds: Set<String>.from(json['addedIds'] as List? ?? const []),
      temporaryIds: Set<String>.from(json['temporaryIds'] as List? ?? const []),
      changedAt: (json['changedAt'] as Map<String, dynamic>? ?? {}).map(
        (key, value) => MapEntry(key, DateTime.parse(value as String)),
      ),
    );
  }
}

/// Older releases saved dates alone. Never infer their contents from today's list.
class CompletionRecord {
  CompletionRecord(
    this.time, {
    this.runId,
    this.title,
    List<ChecklistItem> items = const [],
    Set<String> temporaryIds = const {},
  }) : items = List.unmodifiable(items),
       temporaryIds = Set.unmodifiable(temporaryIds);
  final DateTime time;
  final String? runId;
  final String? title;
  final List<ChecklistItem> items;
  final Set<String> temporaryIds;

  Object toJson() => runId == null
      ? time.toIso8601String()
      : {
          'time': time.toIso8601String(),
          'runId': runId,
          'title': title,
          'items': items.map((e) => e.toJson()).toList(),
          'temporaryIds': temporaryIds.toList(),
        };
  factory CompletionRecord.fromJson(dynamic value) {
    if (value is String) return CompletionRecord(DateTime.parse(value));
    final json = value as Map<String, dynamic>;
    return CompletionRecord(
      DateTime.parse(json['time'] as String),
      runId: json['runId'] as String,
      title: json['title'] as String?,
      items: (json['items'] as List)
          .map((e) => ChecklistItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      temporaryIds: Set<String>.from(json['temporaryIds'] as List),
    );
  }
}
