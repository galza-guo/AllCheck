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
    List<CompletionRecord>? records,
    List<DateTime> completionHistory = const <DateTime>[],
    List<ChecklistReminder> reminders = const <ChecklistReminder>[],
  }) : items = List<ChecklistItem>.unmodifiable(items),
       records = List.unmodifiable(
         records ?? completionHistory.map(CompletionRecord.new),
       ),
       reminders = List<ChecklistReminder>.unmodifiable(reminders);

  final String id;
  final String title;
  final String actionLabel;
  final List<ChecklistItem> items;
  final ChecklistRun run;
  final List<CompletionRecord> records;
  List<DateTime> get completionHistory =>
      records.map((r) => r.time).toList(growable: false);
  List<ChecklistItem> get runItems => run.items ?? items;
  String get runTitle => run.title ?? title;
  String get runAction => run.actionLabel ?? actionLabel;
  DateTime? get lastCompleted => run.completedAt ?? records.lastOrNull?.time;
  int get remaining => runItems.length - checkedCount;

  CompletionRecord? get currentRecord {
    final latest = records.lastOrNull;
    if (!isReady || latest == null) return null;
    if (latest.runId != null) return latest.runId == run.id ? latest : null;
    return run.completedAt == latest.time ? latest : null;
  }

  final List<ChecklistReminder> reminders;

  int get checkedCount =>
      runItems.where((i) => run.checkedItemIds.contains(i.id)).length;

  bool get isReady => runItems.isNotEmpty && remaining == 0;

  int get completionCount => records.length;

  bool get hasActiveReminders =>
      reminders.any((reminder) => reminder.isEnabled);

  Checklist copyWith({
    String? id,
    String? title,
    String? actionLabel,
    List<ChecklistItem>? items,
    ChecklistRun? run,
    List<DateTime>? completionHistory,
    List<CompletionRecord>? records,
    List<ChecklistReminder>? reminders,
  }) {
    return Checklist(
      id: id ?? this.id,
      title: title ?? this.title,
      actionLabel: actionLabel ?? this.actionLabel,
      items: items ?? this.items,
      run: run ?? this.run,
      records:
          records ??
          completionHistory?.map(CompletionRecord.new).toList() ??
          this.records,
      reminders: reminders ?? this.reminders,
    );
  }

  ChecklistRun snapshot(DateTime now) => run.copyWith(
    items: runItems,
    title: runTitle,
    actionLabel: runAction,
    startedAt: run.startedAt ?? (run.started ? run.updatedAt : now),
  );

  /// Only changes within the run affect readiness. Corrections replace
  /// its record while leaving earlier runs untouched.
  Checklist applyRun(ChecklistRun next, {bool practice = false}) {
    final complete =
        next.items!.isNotEmpty &&
        next.items!.every((item) => next.checkedItemIds.contains(item.id));
    final previous = currentRecord;
    final time = previous?.time ?? next.updatedAt;
    return copyWith(
      run: next.copyWith(completedAt: time, clearCompletedAt: !complete),
      records: [
        for (final record in records)
          if (record != previous && record.runId != next.id) record,
        if (complete && !practice)
          CompletionRecord(
            time,
            runId: next.id,
            title: next.title,
            items: next.items!,
            temporaryIds: next.temporaryIds,
          ),
      ],
    );
  }

  Checklist withDefinition({
    required String title,
    required String actionLabel,
    required List<ChecklistItem> items,
  }) {
    if (this.title == title &&
        this.actionLabel == actionLabel &&
        this.items.length == items.length &&
        items.indexed.every(
          (entry) =>
              this.items[entry.$1].id == entry.$2.id &&
              this.items[entry.$1].label == entry.$2.label,
        )) {
      return this;
    }
    // Give an unused, changed list a new identity so an old Watch tap
    // cannot confirm a step whose label has since changed.
    final next = run.started
        ? snapshot(run.updatedAt)
        : ChecklistRun(checkedItemIds: {}, updatedAt: DateTime.now());
    return copyWith(
      title: title,
      actionLabel: actionLabel,
      items: items,
      run: next,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'actionLabel': actionLabel,
    'items': items.map((item) => item.toJson()).toList(),
    'run': run.toJson(),
    'completionHistory': records.map((r) => r.toJson()).toList(),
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
      records:
          (json['completionHistory'] as List<dynamic>? ?? const <dynamic>[])
              .map(CompletionRecord.fromJson)
              .toList(),
      reminders: reminders,
    );
  }
}
