import 'package:checklist/src/app_scope.dart';
import 'package:checklist/src/screens/edit_screen.dart';
import 'package:checklist/src/state/app_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('creates a checklist from the edit form', (tester) async {
    final state = AppState.initialForTesting([]);

    await tester.pumpWidget(
      MaterialApp(
        home: AppScope(
          notifier: state,
          child: const EditScreen(),
        ),
      ),
    );

    await tester.enterText(
      find.byKey(EditScreen.titleFieldKey),
      'Bedtime',
    );
    await tester.enterText(
      find.byKey(EditScreen.actionFieldKey),
      'go to sleep',
    );
    await tester.enterText(
      find.byKey(const ValueKey<String>('item-field-0')),
      'Lock the doors',
    );
    await tester.tap(find.text('Save checklist'));
    await tester.pumpAndSettle();

    expect(state.checklists, hasLength(1));
    expect(state.checklists.single.title, 'Bedtime');
    expect(state.checklists.single.actionLabel, 'go to sleep');
    expect(state.checklists.single.items.single.label, 'Lock the doors');
    expect(state.checklists.single.run.checkedItemIds, isEmpty);
  });
}
