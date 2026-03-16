import 'package:checklist/src/models/checklist.dart';
import 'package:checklist/src/models/checklist_item.dart';
import 'package:checklist/src/models/checklist_run.dart';
import 'package:checklist/src/state/app_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('returns readiness verdict and progress from checked items', () async {
    final checklist = Checklist(
      id: 'send-email',
      title: 'Send Email',
      actionLabel: 'send email',
      items: const [
        ChecklistItem(id: 'recipient', label: 'Recipient'),
        ChecklistItem(id: 'subject', label: 'Subject'),
      ],
      run: ChecklistRun(
        checkedItemIds: {'recipient'},
        updatedAt: DateTime(2026, 3, 16),
      ),
    );

    final state = AppState.initialForTesting([checklist]);

    expect(state.progressFor(checklist.id), 0.5);
    expect(state.verdictFor(checklist.id), 'Not ready to send email');

    await state.toggleItem(checklist.id, 'subject');

    expect(state.progressFor(checklist.id), 1.0);
    expect(state.verdictFor(checklist.id), 'Ready to send email');
  });
}
