import 'package:checklist/src/app.dart';
import 'package:checklist/src/models/checklist.dart';
import 'package:checklist/src/models/checklist_item.dart';
import 'package:checklist/src/models/checklist_run.dart';
import 'package:checklist/src/state/app_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows checklist title, progress, and verdict in the library', (
    tester,
  ) async {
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
      ),
    );

    await tester.pumpWidget(
      ChecklistApp(
        appState: AppState.initialForTesting([checklist]),
      ),
    );

    expect(find.text('CheckList'), findsOneWidget);
    expect(find.text('Leave Home'), findsOneWidget);
    expect(find.text('1 of 2 checked'), findsOneWidget);
    expect(find.text('Not ready to leave home'), findsOneWidget);
  });
}
