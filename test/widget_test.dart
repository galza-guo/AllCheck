import 'package:checklist/src/app.dart';
import 'package:checklist/src/models/checklist.dart';
import 'package:checklist/src/models/checklist_item.dart';
import 'package:checklist/src/models/checklist_run.dart';
import 'package:checklist/src/state/app_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('app boots into the checklist library', (tester) async {
    await tester.pumpWidget(
      ChecklistApp(
        appState: AppState.initialForTesting([
          Checklist(
            id: 'leave-home',
            title: 'Leave Home',
            actionLabel: 'leave home',
            items: const [
              ChecklistItem(id: 'keys', label: 'Keys'),
            ],
            run: ChecklistRun(
              checkedItemIds: const <String>{},
              updatedAt: DateTime(2026, 3, 16),
            ),
          ),
        ]),
      ),
    );

    expect(find.text('CheckList'), findsOneWidget);
    expect(find.text('Leave Home'), findsOneWidget);
    expect(find.byIcon(Icons.add), findsOneWidget);
    expect(find.text('New checklist'), findsNothing);
  });
}
