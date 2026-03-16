import 'package:checklist/src/app_scope.dart';
import 'package:checklist/src/models/checklist.dart';
import 'package:checklist/src/models/checklist_item.dart';
import 'package:checklist/src/models/checklist_run.dart';
import 'package:checklist/src/screens/run_screen.dart';
import 'package:checklist/src/state/app_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows checklist actions inside the run screen menu', (tester) async {
    final checklist = Checklist(
      id: 'send-email',
      title: 'Send Email',
      actionLabel: 'send email',
      items: const [
        ChecklistItem(id: 'recipient', label: 'Recipient'),
      ],
      run: ChecklistRun(
        checkedItemIds: const <String>{},
        updatedAt: DateTime(2026, 3, 16),
      ),
    );
    final state = AppState.initialForTesting([checklist]);

    await tester.pumpWidget(
      MaterialApp(
        home: AppScope(
          notifier: state,
          child: const RunScreen(checklistId: 'send-email'),
        ),
      ),
    );

    await tester.tap(find.byIcon(Icons.more_horiz));
    await tester.pumpAndSettle();

    expect(find.text('Edit'), findsOneWidget);
    expect(find.text('Duplicate'), findsOneWidget);
    expect(find.text('Start over'), findsOneWidget);
    expect(find.text('Delete'), findsOneWidget);
  });

  testWidgets('shows a bottom-line verdict and can start over from the menu', (tester) async {
    final checklist = Checklist(
      id: 'send-email',
      title: 'Send Email',
      actionLabel: 'send email',
      items: const [
        ChecklistItem(id: 'recipient', label: 'Recipient'),
        ChecklistItem(id: 'subject', label: 'Subject'),
      ],
      run: ChecklistRun(
        checkedItemIds: {'recipient', 'subject'},
        updatedAt: DateTime(2026, 3, 16),
      ),
    );
    final state = AppState.initialForTesting([checklist]);

    await tester.pumpWidget(
      MaterialApp(
        home: AppScope(
          notifier: state,
          child: const RunScreen(checklistId: 'send-email'),
        ),
      ),
    );

    final readyVerdict = tester.widget<Text>(
      find.byKey(const ValueKey<String>('run-verdict')),
    );
    final readySpan = readyVerdict.textSpan! as TextSpan;
    final readySpans = readySpan.children!;
    final readyLead = readySpans.first as TextSpan;

    expect(readyVerdict.textAlign, TextAlign.center);
    expect(readyVerdict.textSpan!.toPlainText(), 'Ready to send email');
    expect(readyLead.text, 'Ready');
    expect(readyLead.style?.fontStyle, FontStyle.italic);
    expect(find.text('2 of 2 checked'), findsNothing);
    expect(find.text('All set. You can move on or start over for a fresh pass.'), findsNothing);
    expect(find.text('Finish every item to turn this routine green.'), findsNothing);
    expect(find.text('Done for now'), findsNothing);
    expect(find.text('Start over'), findsNothing);

    await tester.tap(find.byIcon(Icons.more_horiz));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start over'));
    await tester.pumpAndSettle();

    final notReadyVerdict = tester.widget<Text>(
      find.byKey(const ValueKey<String>('run-verdict')),
    );
    final notReadySpan = notReadyVerdict.textSpan! as TextSpan;
    final notReadySpans = notReadySpan.children!;
    final notReadyLead = notReadySpans.first as TextSpan;

    expect(notReadyVerdict.textSpan!.toPlainText(), 'Not ready to send email');
    expect(notReadyLead.text, 'Not ready');
    expect(notReadyLead.style?.fontStyle, FontStyle.italic);
    expect(find.text('0 of 2 checked'), findsNothing);
  });
}
