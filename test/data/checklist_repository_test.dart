import 'dart:io';

import 'package:checklist/src/data/checklist_repository.dart';
import 'package:checklist/src/models/checklist.dart';
import 'package:checklist/src/models/checklist_item.dart';
import 'package:checklist/src/models/checklist_run.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('saves and reloads checklists from disk', () async {
    final tempDir = await Directory.systemTemp.createTemp(
      'checklist_repo_test_',
    );
    addTearDown(() => tempDir.delete(recursive: true));

    final repository = ChecklistRepository.forTesting(tempDir.path);
    final checklists = [
      Checklist(
        id: 'send-document',
        title: 'Send Document',
        actionLabel: 'send document',
        items: const [
          ChecklistItem(id: 'filename', label: 'Correct file name'),
        ],
        run: ChecklistRun(
          checkedItemIds: {'filename'},
          updatedAt: DateTime(2026, 3, 16),
        ),
      ),
    ];

    await repository.saveAll(checklists);
    final loaded = await repository.loadAll();

    expect(loaded, hasLength(1));
    expect(loaded.single.title, 'Send Document');
    expect(loaded.single.run.checkedItemIds, {'filename'});
  });
}
