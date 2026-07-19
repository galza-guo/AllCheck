import 'package:checklist/src/app.dart';
import 'package:checklist/src/models/checklist.dart';
import 'package:checklist/src/models/checklist_item.dart';
import 'package:checklist/src/models/checklist_reminder.dart';
import 'package:checklist/src/models/onboarding_progress.dart';
import 'package:checklist/src/models/checklist_run.dart';
import 'package:checklist/src/onboarding/onboarding_keys.dart';
import 'package:checklist/src/screens/edit_screen.dart';
import 'package:checklist/src/state/app_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('creates a checklist from the compact edit form', (tester) async {
    final state = AppState.initialForTesting([]);

    await tester.pumpWidget(
      ChecklistApp(appState: state, home: const EditScreen()),
    );

    expect(find.text('Title'), findsOneWidget);
    expect(find.text('Action'), findsOneWidget);
    expect(find.text('Add'), findsOneWidget);
    expect(find.byKey(EditScreen.saveButtonKey), findsOneWidget);
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);
    expect(find.text('Delete checklist'), findsNothing);
    expect(find.byKey(EditScreen.deleteButtonKey), findsNothing);

    await tester.enterText(find.byKey(EditScreen.titleFieldKey), 'Bedtime');
    await tester.enterText(
      find.byKey(EditScreen.actionFieldKey),
      'go to sleep',
    );
    await tester.enterText(
      find.byKey(const ValueKey<String>('item-field-0')),
      'Lock the doors',
    );
    await tester.tap(find.byKey(EditScreen.saveButtonKey));
    await tester.pumpAndSettle();

    expect(state.checklists, hasLength(1));
    expect(state.checklists.single.title, 'Bedtime');
    expect(state.checklists.single.actionLabel, 'go to sleep');
    expect(state.checklists.single.items.single.label, 'Lock the doors');
    expect(state.checklists.single.run.checkedItemIds, isEmpty);
  });

  testWidgets('deletes a checklist from the edit screen after confirmation', (
    tester,
  ) async {
    final checklist = Checklist(
      id: 'send-email',
      title: 'Send Email',
      actionLabel: 'send email',
      items: const [ChecklistItem(id: 'recipient', label: 'Recipient')],
      run: ChecklistRun(
        checkedItemIds: const <String>{},
        updatedAt: DateTime(2026, 3, 16),
      ),
    );
    final state = AppState.initialForTesting([checklist]);

    await tester.pumpWidget(
      ChecklistApp(
        appState: state,
        home: const EditScreen(checklistId: 'send-email'),
      ),
    );

    expect(find.byKey(EditScreen.deleteButtonKey), findsOneWidget);
    expect(find.byIcon(Icons.delete_outline), findsOneWidget);

    await tester.tap(find.byKey(EditScreen.deleteButtonKey));
    await tester.pumpAndSettle();

    expect(find.text('Delete checklist?'), findsOneWidget);
    expect(find.text('This cannot be undone.'), findsOneWidget);

    await tester.tap(find.text('Delete').last);
    await tester.pumpAndSettle();

    expect(state.checklists, isEmpty);
  });

  testWidgets('adds two daily reminders while creating a checklist', (
    tester,
  ) async {
    final state = AppState.initialForTesting([]);

    await tester.pumpWidget(
      ChecklistApp(appState: state, home: const EditScreen()),
    );
    await tester.enterText(find.byKey(EditScreen.titleFieldKey), 'Bedtime');
    await tester.enterText(
      find.byKey(EditScreen.actionFieldKey),
      'go to sleep',
    );
    await tester.enterText(
      find.byKey(const ValueKey<String>('item-field-0')),
      'Lock the doors',
    );
    tester.testTextInput.hide();
    await tester.pumpAndSettle();

    expect(find.text('Remind me'), findsNothing);
    expect(find.text('Add a reminder'), findsOneWidget);
    expect(find.text('Get a notification to check this list.'), findsNothing);
    expect(find.byType(AlertDialog), findsNothing);
    await tester.tap(find.byKey(EditScreen.addReminderKey));
    await tester.pumpAndSettle();
    expect(find.text('Add a reminder'), findsNothing);
    expect(find.text('Add another reminder'), findsOneWidget);
    expect(
      tester
          .widget<Switch>(find.byKey(EditScreen.reminderEnabledKeyAt(0)))
          .value,
      isTrue,
    );
    expect(find.byKey(EditScreen.reminderDateKey), findsOneWidget);
    await tester.ensureVisible(find.byKey(EditScreen.reminderRepeatKey));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(EditScreen.reminderRepeatKey));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Weekly').last);
    await tester.pumpAndSettle();
    for (
      var weekday = DateTime.monday;
      weekday <= DateTime.sunday;
      weekday += 1
    ) {
      if (!_weekdayButtonIsSelected(tester, weekday)) {
        await tester.tap(
          find.byKey(EditScreen.reminderWeekdayKeyAt(0, weekday)),
        );
        await tester.pumpAndSettle();
      }
    }
    expect(find.byKey(EditScreen.reminderDateKey), findsNothing);
    expect(find.byKey(EditScreen.reminderTimeKey), findsOneWidget);
    await tester.ensureVisible(find.byKey(EditScreen.addReminderKey));
    await tester.tap(find.byKey(EditScreen.addReminderKey));
    await tester.pumpAndSettle();

    expect(find.text('Reminder 1'), findsNothing);
    expect(find.text('Reminder 2'), findsNothing);
    expect(find.byKey(EditScreen.reminderRowKeyAt(0)), findsOneWidget);
    expect(find.byKey(EditScreen.reminderRowKeyAt(1)), findsOneWidget);
    expect(find.byKey(EditScreen.reminderRepeatKeyAt(0)), findsNothing);
    expect(find.byKey(EditScreen.reminderRepeatKeyAt(1)), findsOneWidget);
    expect(find.byKey(EditScreen.reminderEnabledKeyAt(1)), findsOneWidget);
    expect(find.byKey(EditScreen.reminderDateKeyAt(1)), findsNothing);
    expect(find.byKey(EditScreen.reminderTimeKeyAt(1)), findsOneWidget);
    await tester.tap(find.byKey(EditScreen.reminderRowKeyAt(0)));
    await tester.pumpAndSettle();
    expect(find.byKey(EditScreen.reminderRepeatKeyAt(0)), findsOneWidget);
    expect(find.byKey(EditScreen.reminderRepeatKeyAt(1)), findsNothing);
    expect(find.byKey(EditScreen.reminderDeleteKeyAt(0)), findsOneWidget);

    await tester.ensureVisible(find.byKey(EditScreen.saveButtonKey));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(EditScreen.saveButtonKey));
    await tester.pumpAndSettle();

    expect(state.checklists.single.reminders, hasLength(2));
    expect(
      state.checklists.single.reminders.every(
        (reminder) =>
            reminder.repeat == ReminderRepeat.weekly &&
            reminder.weekdays.length == 7,
      ),
      isTrue,
    );
    expect(state.checklists.single.reminders.first.hour, 9);
    expect(state.checklists.single.reminders.last.hour, 17);
  });

  testWidgets('uses direct selectors for weekly, monthly, and yearly repeats', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final state = AppState.initialForTesting([]);

    await tester.pumpWidget(
      ChecklistApp(appState: state, home: const EditScreen()),
    );
    await tester.enterText(find.byKey(EditScreen.titleFieldKey), 'Taxes');
    await tester.enterText(find.byKey(EditScreen.actionFieldKey), 'file taxes');
    await tester.enterText(
      find.byKey(const ValueKey<String>('item-field-0')),
      'Gather documents',
    );
    tester.testTextInput.hide();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(EditScreen.addReminderKey));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(EditScreen.reminderRepeatKey));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(EditScreen.reminderRepeatKey));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Weekly').last);
    await tester.pumpAndSettle();

    expect(find.byKey(EditScreen.reminderDateKey), findsNothing);
    final weekdayLabels = ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su'];
    for (var index = 0; index < weekdayLabels.length; index += 1) {
      final button = tester.widget<OutlinedButton>(
        find.byKey(EditScreen.reminderWeekdayKeyAt(0, index + 1)),
      );
      expect((button.child as Text).data, weekdayLabels[index]);
      expect(
        button.style?.shape?.resolve(const <WidgetState>{}),
        isA<CircleBorder>(),
      );
    }
    final initiallySelectedWeekday = List<int>.generate(
      7,
      (index) => index + 1,
    ).singleWhere((weekday) => _weekdayButtonIsSelected(tester, weekday));
    final additionalWeekday = initiallySelectedWeekday == DateTime.friday
        ? DateTime.monday
        : DateTime.friday;
    await tester.tap(
      find.byKey(EditScreen.reminderWeekdayKeyAt(0, additionalWeekday)),
    );
    await tester.pumpAndSettle();
    for (final weekday in [initiallySelectedWeekday, additionalWeekday]) {
      expect(_weekdayButtonIsSelected(tester, weekday), isTrue);
    }

    await tester.tap(find.byKey(EditScreen.reminderRepeatKey));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Monthly').last);
    await tester.pumpAndSettle();

    expect(find.byKey(EditScreen.reminderMonthlyDayKeyAt(0)), findsOneWidget);
    expect(find.byKey(EditScreen.reminderDateKey), findsNothing);
    await tester.tap(find.byKey(EditScreen.reminderMonthlyDayKeyAt(0)));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    await tester.tap(find.text('31').last);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(EditScreen.reminderRepeatKey));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Yearly').last);
    await tester.pumpAndSettle();

    expect(find.byKey(EditScreen.reminderYearlyMonthKeyAt(0)), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget.key is ValueKey<String> &&
            (widget.key! as ValueKey<String>).value.startsWith(
              'reminder-yearly-day-0-',
            ),
      ),
      findsOneWidget,
    );
    expect(find.byKey(EditScreen.reminderDateKey), findsNothing);
    expect(find.text('Repeat'), findsNothing);
    expect(find.text('Month'), findsNothing);
    expect(find.text('Day'), findsNothing);
    await tester.tap(find.byKey(EditScreen.reminderYearlyMonthKeyAt(0)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Feb').last);
    await tester.pumpAndSettle();
    expect(
      find.byKey(EditScreen.reminderYearlyDayKeyAt(0, DateTime.february)),
      findsOneWidget,
    );
    await tester.tap(find.byKey(EditScreen.reminderEnabledKeyAt(0)));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(EditScreen.saveButtonKey));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(EditScreen.saveButtonKey));
    await tester.pumpAndSettle();

    final saved = state.checklists.single.reminders.single;
    expect(saved.isEnabled, isFalse);
    expect(saved.repeat, ReminderRepeat.yearly);
    expect(saved.scheduledAt.month, DateTime.february);
    expect(saved.scheduledAt.day, 29);
  });

  testWidgets('shows item numbers on the left and controls on the right', (
    tester,
  ) async {
    final checklist = Checklist(
      id: 'leave-home',
      title: 'Leave Home',
      actionLabel: 'leave home',
      items: const [ChecklistItem(id: 'first', label: 'Keys')],
      run: ChecklistRun(
        checkedItemIds: const <String>{},
        updatedAt: DateTime(2026, 3, 16),
      ),
    );
    final state = AppState.initialForTesting([checklist]);

    await tester.pumpWidget(
      ChecklistApp(
        appState: state,
        home: const EditScreen(checklistId: 'leave-home'),
      ),
    );

    final titleFieldX = tester
        .getTopLeft(find.byKey(EditScreen.titleFieldKey))
        .dx;
    final actionFieldX = tester
        .getTopLeft(find.byKey(EditScreen.actionFieldKey))
        .dx;
    final itemFieldX = tester
        .getTopLeft(find.byKey(const ValueKey<String>('item-field-0')))
        .dx;
    final itemNumberX = tester
        .getTopLeft(find.byKey(const ValueKey<String>('item-number-first')))
        .dx;
    final dragHandleX = tester
        .getCenter(find.byKey(const ValueKey<String>('item-drag-first')))
        .dx;
    final removeButtonX = tester
        .getCenter(find.byKey(const ValueKey<String>('item-remove-first')))
        .dx;
    final dragHandleRect = tester.getRect(
      find.byKey(const ValueKey<String>('item-drag-first')),
    );
    final removeButtonRect = tester.getRect(
      find.byKey(const ValueKey<String>('item-remove-first')),
    );
    final itemFieldRect = tester.getRect(
      find.byKey(const ValueKey<String>('item-field-0')),
    );
    final addIconRight = tester.getRect(find.byIcon(Icons.add)).right;
    final itemNumberRight = tester
        .getRect(find.byKey(const ValueKey<String>('item-number-first')))
        .right;
    final addLabelX = tester.getTopLeft(find.text('Add')).dx;

    expect(actionFieldX, titleFieldX);
    expect(itemFieldX, titleFieldX);
    expect(itemNumberX, lessThan(itemFieldX));
    expect(dragHandleX, greaterThan(itemFieldRect.right));
    expect(removeButtonX, greaterThan(itemFieldRect.right));
    expect(find.byIcon(Icons.reorder), findsOneWidget);
    expect(find.byIcon(Icons.delete), findsOneWidget);
    expect(addIconRight, itemNumberRight);
    expect(addLabelX, itemFieldX);
    expect(dragHandleRect.left, lessThan(removeButtonRect.left));
  });

  testWidgets('reorders items before saving', (tester) async {
    final checklist = Checklist(
      id: 'leave-home',
      title: 'Leave Home',
      actionLabel: 'leave home',
      items: const [
        ChecklistItem(id: 'first', label: 'Keys'),
        ChecklistItem(id: 'second', label: 'Wallet'),
      ],
      run: ChecklistRun(
        checkedItemIds: const <String>{},
        updatedAt: DateTime(2026, 3, 16),
      ),
    );
    final state = AppState.initialForTesting([checklist]);

    await tester.pumpWidget(
      ChecklistApp(
        appState: state,
        home: const EditScreen(checklistId: 'leave-home'),
      ),
    );

    final gesture = await tester.startGesture(
      tester.getCenter(find.byKey(const ValueKey<String>('item-drag-second'))),
    );
    await tester.pump(const Duration(milliseconds: 150));
    await gesture.moveBy(const Offset(0, -220));
    await tester.pump(const Duration(milliseconds: 300));
    await gesture.up();
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(EditScreen.saveButtonKey));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(EditScreen.saveButtonKey));
    await tester.pumpAndSettle();

    expect(state.checklists.single.items.map((item) => item.label).toList(), [
      'Wallet',
      'Keys',
    ]);
  });

  testWidgets('prompts to save or discard when leaving with unsaved changes', (
    tester,
  ) async {
    final checklist = Checklist(
      id: 'leave-home',
      title: 'Leave Home',
      actionLabel: 'leave home',
      items: const [ChecklistItem(id: 'keys', label: 'Keys')],
      run: ChecklistRun(
        checkedItemIds: const <String>{},
        updatedAt: DateTime(2026, 3, 16),
      ),
    );
    final state = AppState.initialForTesting([checklist]);

    await tester.pumpWidget(
      ChecklistApp(
        appState: state,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const EditScreen(checklistId: 'leave-home'),
                ),
              );
            },
            child: const Text('Open'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(EditScreen.titleFieldKey), 'Leave Later');
    await tester.pump();

    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.text('Save changes?'), findsOneWidget);
    expect(find.text('Discard'), findsOneWidget);
    expect(find.text('Save'), findsWidgets);
    expect(find.text('Cancel'), findsOneWidget);
  });

  testWidgets(
    'mounts the title row onboarding target during editor completion',
    (tester) async {
      final state = AppState.initialForTesting(
        [],
        onboardingProgress: const OnboardingProgress(
          hasSeenOnboarding: false,
          step: OnboardingStep.editorCompletion,
          hasShownLibraryPrompt: true,
        ),
      );

      await tester.pumpWidget(
        ChecklistApp(appState: state, home: const EditScreen()),
      );

      expect(find.byKey(OnboardingKeys.editTitleRow), findsOneWidget);
      expect(find.byKey(EditScreen.titleFieldKey), findsOneWidget);
    },
  );
}

bool _weekdayButtonIsSelected(WidgetTester tester, int weekday) {
  final button = tester.widget<OutlinedButton>(
    find.byKey(EditScreen.reminderWeekdayKeyAt(0, weekday)),
  );
  return button.style?.backgroundColor?.resolve(const <WidgetState>{}) !=
      Colors.transparent;
}
