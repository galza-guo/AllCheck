import 'package:checklist/src/app.dart';
import 'package:checklist/src/models/checklist.dart';
import 'package:checklist/src/models/checklist_item.dart';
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

  testWidgets(
    'aligns item fields with title and action inputs while keeping tools on the left',
    (tester) async {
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
      final dragToRemoveGap = removeButtonRect.left - dragHandleRect.right;
      final removeToFieldGap = itemFieldRect.left - removeButtonRect.right;

      expect(actionFieldX, titleFieldX);
      expect(itemFieldX, titleFieldX);
      expect(dragHandleX, lessThan(itemFieldX));
      expect(removeButtonX, lessThan(itemFieldX));
      expect((dragToRemoveGap - removeToFieldGap).abs(), lessThanOrEqualTo(4));
    },
  );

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
