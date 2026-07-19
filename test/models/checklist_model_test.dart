import 'package:checklist/src/models/checklist.dart';
import 'package:checklist/src/models/checklist_item.dart';
import 'package:checklist/src/models/checklist_reminder.dart';
import 'package:checklist/src/models/checklist_run.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('serializes and deserializes a checklist with run state', () {
    final completedAt = DateTime(2026, 3, 15, 9, 30);
    final checklist = Checklist(
      id: 'leave-home',
      title: 'Leave Home',
      actionLabel: 'leave home',
      items: const [
        ChecklistItem(id: 'keys', label: 'Keys'),
        ChecklistItem(id: 'wallet', label: 'Wallet'),
      ],
      run: ChecklistRun(
        checkedItemIds: {'keys'},
        updatedAt: DateTime(2026, 3, 16),
        completedAt: completedAt,
      ),
      completionHistory: [completedAt],
      reminders: [
        ChecklistReminder(
          id: 'morning',
          scheduledAt: DateTime(2026, 3, 20, 8, 15),
          repeat: ReminderRepeat.daily,
        ),
        ChecklistReminder(
          id: 'evening',
          scheduledAt: DateTime(2026, 3, 20, 18),
          repeat: ReminderRepeat.daily,
          isEnabled: false,
        ),
      ],
    );

    final json = checklist.toJson();
    final roundTrip = Checklist.fromJson(json);

    expect(roundTrip.id, 'leave-home');
    expect(roundTrip.title, 'Leave Home');
    expect(roundTrip.actionLabel, 'leave home');
    expect(roundTrip.items, hasLength(2));
    expect(roundTrip.run.checkedItemIds, {'keys'});
    expect(roundTrip.run.updatedAt, DateTime(2026, 3, 16));
    expect(roundTrip.run.completedAt, completedAt);
    expect(roundTrip.completionHistory, [completedAt]);
    expect(roundTrip.reminders, hasLength(2));
    expect(roundTrip.reminders.first.id, 'morning');
    expect(roundTrip.reminders.first.date, DateTime(2026, 3, 20));
    expect(roundTrip.reminders.first.hour, 8);
    expect(roundTrip.reminders.first.minute, 15);
    expect(roundTrip.reminders.last.repeat, ReminderRepeat.daily);
    expect(roundTrip.reminders.last.isEnabled, isFalse);
    expect(roundTrip.hasActiveReminders, isTrue);
  });

  test('loads older checklist data without completion fields', () {
    final checklist = Checklist.fromJson({
      'id': 'leave-home',
      'title': 'Leave Home',
      'actionLabel': 'leave home',
      'items': [
        {'id': 'keys', 'label': 'Keys'},
      ],
      'run': {
        'checkedItemIds': <String>[],
        'updatedAt': '2026-03-16T00:00:00.000',
      },
    });

    expect(checklist.completionHistory, isEmpty);
    expect(checklist.run.completedAt, isNull);
    expect(checklist.reminders, isEmpty);
  });

  test('migrates an older single reminder into the reminder list', () {
    final checklist = Checklist.fromJson({
      'id': 'leave-home',
      'title': 'Leave Home',
      'actionLabel': 'leave home',
      'items': <dynamic>[],
      'run': {
        'checkedItemIds': <String>[],
        'updatedAt': '2026-03-16T00:00:00.000',
      },
      'reminder': {
        'scheduledAt': '2026-03-20T08:15:00.000',
        'repeat': 'weekly',
      },
    });

    expect(checklist.reminders, hasLength(1));
    expect(checklist.reminders.single.id, 'legacy');
    expect(checklist.reminders.single.repeat, ReminderRepeat.weekly);
    expect(checklist.reminders.single.isEnabled, isTrue);
  });

  test('persists explicit weekly recurrence choices', () {
    final reminder = ChecklistReminder(
      id: 'workdays',
      scheduledAt: DateTime(2026, 7, 20, 9, 30),
      repeat: ReminderRepeat.weekly,
      weekdays: const {DateTime.monday, DateTime.wednesday, DateTime.friday},
    );

    final roundTrip = ChecklistReminder.fromJson(reminder.toJson());

    expect(roundTrip.hour, 9);
    expect(roundTrip.minute, 30);
    expect(roundTrip.weekdays, {
      DateTime.monday,
      DateTime.wednesday,
      DateTime.friday,
    });
  });
}
