import 'package:checklist/src/app.dart';
import 'package:checklist/src/data/starter_checklists.dart';
import 'package:checklist/src/models/checklist.dart';
import 'package:checklist/src/models/checklist_reminder.dart';
import 'package:checklist/src/notifications/checklist_reminder_scheduler.dart';
import 'package:checklist/src/screens/run_screen.dart';
import 'package:checklist/src/state/app_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('daily reminders use the next matching time, not their saved date', () {
    final reminder = ChecklistReminder(
      id: 'morning',
      scheduledAt: DateTime(2020, 1, 1, 9),
      repeat: ReminderRepeat.daily,
    );

    expect(
      nextReminderOccurrence(reminder, DateTime(2026, 7, 19, 8)),
      DateTime(2026, 7, 19, 9),
    );
    expect(
      nextReminderOccurrence(reminder, DateTime(2026, 7, 19, 10)),
      DateTime(2026, 7, 20, 9),
    );
  });

  test('other repeating reminders advance by their selected interval', () {
    final now = DateTime(2026, 7, 19, 10);

    expect(
      nextReminderOccurrence(
        ChecklistReminder(
          id: 'weekly',
          scheduledAt: DateTime(2020, 1, 6, 9), // Monday.
          repeat: ReminderRepeat.weekly,
        ),
        now,
      ),
      DateTime(2026, 7, 20, 9),
    );
    expect(
      nextReminderOccurrence(
        ChecklistReminder(
          id: 'monthly',
          scheduledAt: DateTime(2020, 1, 31, 9),
          repeat: ReminderRepeat.monthly,
        ),
        DateTime(2026, 2, 1),
      ),
      DateTime(2026, 3, 31, 9),
    );
    expect(
      nextReminderOccurrence(
        ChecklistReminder(
          id: 'yearly',
          scheduledAt: DateTime(2020, 2, 29, 9),
          repeat: ReminderRepeat.yearly,
        ),
        now,
      ),
      DateTime(2028, 2, 29, 9),
    );
  });

  test('weekly reminders create an occurrence for every selected weekday', () {
    final reminder = ChecklistReminder(
      id: 'workdays',
      scheduledAt: DateTime(2026, 7, 20, 9),
      repeat: ReminderRepeat.weekly,
      weekdays: const {DateTime.monday, DateTime.wednesday, DateTime.friday},
    );

    final occurrences = nextReminderOccurrences(
      reminder,
      DateTime(2026, 7, 19, 10),
    );

    expect(occurrences, hasLength(3));
    expect(occurrences.map((occurrence) => occurrence.scheduledAt), [
      DateTime(2026, 7, 20, 9),
      DateTime(2026, 7, 22, 9),
      DateTime(2026, 7, 24, 9),
    ]);
  });

  test('replaces and removes multiple checklist reminders', () async {
    final scheduler = _RecordingReminderScheduler();
    final checklist = starterChecklists().first;
    final state = AppState.initialForTesting([
      checklist,
    ], reminderScheduler: scheduler);
    final reminder = ChecklistReminder(
      id: 'morning',
      scheduledAt: DateTime(2027, 1, 2, 9, 30),
      repeat: ReminderRepeat.daily,
    );
    final eveningReminder = ChecklistReminder(
      id: 'evening',
      scheduledAt: DateTime(2027, 1, 2, 18),
      repeat: ReminderRepeat.daily,
    );

    expect(
      await state.setReminders(checklist.id, [reminder, eveningReminder]),
      isTrue,
    );
    expect(scheduler.scheduled.single.reminders, [reminder, eveningReminder]);
    expect(state.checklistById(checklist.id).reminders, [
      reminder,
      eveningReminder,
    ]);

    await state.setReminders(checklist.id, []);
    expect(scheduler.scheduled.last.reminders, isEmpty);
    expect(state.checklistById(checklist.id).reminders, isEmpty);

    await state.setReminders(checklist.id, [reminder]);
    await state.deleteChecklist(checklist.id);
    expect(scheduler.cancelled, [checklist.id]);
    expect(state.checklists, isEmpty);
  });

  testWidgets('opens the matching checklist when a reminder is tapped', (
    tester,
  ) async {
    final checklist = starterChecklists().first;
    final state = AppState.initialForTesting([checklist]);
    final tapController = ReminderTapController();

    await tester.pumpWidget(
      ChecklistApp(appState: state, reminderTapController: tapController),
    );

    tapController.selectChecklist(checklist.id);
    await tester.pumpAndSettle();

    expect(find.byType(RunScreen), findsOneWidget);
    expect(find.text(checklist.title), findsOneWidget);
  });
}

class _RecordingReminderScheduler implements ChecklistReminderScheduler {
  final List<Checklist> scheduled = [];
  final List<String> cancelled = [];

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> replace(
    Checklist previous,
    Checklist next, {
    bool requestPermission = true,
  }) async {
    scheduled.add(next);
    return true;
  }

  @override
  Future<void> cancel(Checklist checklist) async {
    cancelled.add(checklist.id);
  }

  @override
  Future<void> restoreAll(List<Checklist> checklists) async {}
}
