import 'checklist_item.dart';
import 'checklist_reminder.dart';
import 'checklist_run.dart';

class Checklist {
  Checklist({
    required this.id,
    required this.title,
    required this.actionLabel,
    required List<ChecklistItem> items,
    required this.run,
    List<DateTime> completionHistory = const <DateTime>[],
    List<ChecklistReminder> reminders = const <ChecklistReminder>[],
  }) : items = List<ChecklistItem>.unmodifiable(items),
       completionHistory = List<DateTime>.unmodifiable(completionHistory),
       reminders = List<ChecklistReminder>.unmodifiable(reminders);

  final String id;
  final String title;
  final String actionLabel;
  final List<ChecklistItem> items;
  final ChecklistRun run;
  final List<DateTime> completionHistory;
  final List<ChecklistReminder> reminders;

  int get checkedCount => run.checkedItemIds.length;

  bool get isReady => items.isNotEmpty && checkedCount == items.length;

  int get completionCount => completionHistory.length;

  bool get hasActiveReminders =>
      reminders.any((reminder) => reminder.isEnabled);

  Checklist copyWith({
    String? id,
    String? title,
    String? actionLabel,
    List<ChecklistItem>? items,
    ChecklistRun? run,
    List<DateTime>? completionHistory,
    List<ChecklistReminder>? reminders,
  }) {
    return Checklist(
      id: id ?? this.id,
      title: title ?? this.title,
      actionLabel: actionLabel ?? this.actionLabel,
      items: items ?? this.items,
      run: run ?? this.run,
      completionHistory: completionHistory ?? this.completionHistory,
      reminders: reminders ?? this.reminders,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'actionLabel': actionLabel,
    'items': items.map((item) => item.toJson()).toList(),
    'run': run.toJson(),
    'completionHistory': completionHistory
        .map((completedAt) => completedAt.toIso8601String())
        .toList(),
    if (reminders.isNotEmpty)
      'reminders': reminders.map((reminder) => reminder.toJson()).toList(),
  };

  factory Checklist.fromJson(Map<String, dynamic> json) {
    final remindersJson = json['reminders'] as List<dynamic>?;
    final legacyReminder = json['reminder'];
    final reminders = remindersJson != null
        ? remindersJson.indexed
              .map(
                (entry) => ChecklistReminder.fromJson(
                  entry.$2 as Map<String, dynamic>,
                  fallbackId: 'reminder-${entry.$1}',
                ),
              )
              .toList()
        : legacyReminder == null
        ? <ChecklistReminder>[]
        : <ChecklistReminder>[
            ChecklistReminder.fromJson(
              legacyReminder as Map<String, dynamic>,
              fallbackId: 'legacy',
            ),
          ];

    return Checklist(
      id: json['id'] as String,
      title: json['title'] as String,
      actionLabel: json['actionLabel'] as String,
      items: (json['items'] as List<dynamic>)
          .map((item) => ChecklistItem.fromJson(item as Map<String, dynamic>))
          .toList(),
      run: ChecklistRun.fromJson(json['run'] as Map<String, dynamic>),
      completionHistory:
          (json['completionHistory'] as List<dynamic>? ?? const <dynamic>[])
              .map((completedAt) => DateTime.parse(completedAt as String))
              .toList(),
      reminders: reminders,
    );
  }
}
