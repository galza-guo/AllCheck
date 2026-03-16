import 'package:checklist/src/data/checklist_repository.dart';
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

  test('bootstraps starter checklists when storage is empty', () async {
    final state = await AppState.bootstrap(
      repository: ChecklistRepository.inMemory(),
    );

    expect(state.checklists.map((checklist) => checklist.title), contains('Leave Home'));
    expect(state.checklists.map((checklist) => checklist.title), contains('Send Email'));
    expect(
      state.checklists.map((checklist) => checklist.title),
      contains('Send Document'),
    );
  });

  test('startOver clears the current run state', () async {
    final checklist = Checklist(
      id: 'leave-home',
      title: 'Leave Home',
      actionLabel: 'leave home',
      items: const [
        ChecklistItem(id: 'keys', label: 'Keys'),
        ChecklistItem(id: 'wallet', label: 'Wallet'),
      ],
      run: ChecklistRun(
        checkedItemIds: {'keys', 'wallet'},
        updatedAt: DateTime(2026, 3, 16),
      ),
    );

    final state = AppState.initialForTesting([checklist]);

    await state.startOver(checklist.id);

    expect(state.progressFor(checklist.id), 0);
    expect(state.verdictFor(checklist.id), 'Not ready to leave home');
    expect(state.checklistById(checklist.id).run.checkedItemIds, isEmpty);
  });

  test('duplicateChecklist copies structure with a fresh run', () async {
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

    final duplicate = await state.duplicateChecklist(checklist.id);

    expect(state.checklists, hasLength(2));
    expect(duplicate.id, isNot(checklist.id));
    expect(duplicate.title, 'Send Email Copy');
    expect(duplicate.actionLabel, checklist.actionLabel);
    expect(duplicate.run.checkedItemIds, isEmpty);
    expect(
      duplicate.items.map((item) => item.label).toList(),
      ['Recipient', 'Subject'],
    );
  });

  test('updateChecklist preserves checked items that still match by label', () async {
    final checklist = Checklist(
      id: 'send-document',
      title: 'Send Document',
      actionLabel: 'send document',
      items: const [
        ChecklistItem(id: 'filename', label: 'Correct file name'),
        ChecklistItem(id: 'comments', label: 'Comments removed'),
        ChecklistItem(id: 'formatting', label: 'Formatting checked'),
      ],
      run: ChecklistRun(
        checkedItemIds: {'filename', 'comments'},
        updatedAt: DateTime(2026, 3, 16),
      ),
    );

    final state = AppState.initialForTesting([checklist]);

    await state.updateChecklist(
      checklistId: checklist.id,
      title: 'Send Document',
      actionLabel: 'send document',
      itemLabels: const [
        'Correct file name',
        'Formatting checked',
        'Footnotes reviewed',
      ],
    );

    final updated = state.checklistById(checklist.id);

    expect(updated.items.map((item) => item.label).toList(), [
      'Correct file name',
      'Formatting checked',
      'Footnotes reviewed',
    ]);
    expect(updated.run.checkedItemIds, hasLength(1));
    expect(state.progressFor(checklist.id), closeTo(1 / 3, 0.0001));
    expect(state.verdictFor(checklist.id), 'Not ready to send document');
    expect(
      updated.items
          .where((item) => updated.run.checkedItemIds.contains(item.id))
          .map((item) => item.label)
          .toList(),
      ['Correct file name'],
    );
  });
}
