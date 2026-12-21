import 'dart:convert';
import 'dart:io';

import 'package:checklist/src/data/app_preferences_repository.dart';
import 'package:checklist/src/data/checklist_repository.dart';
import 'package:checklist/src/data/starter_checklists.dart';
import 'package:checklist/src/models/checklist.dart';
import 'package:checklist/src/models/checklist_item.dart';
import 'package:checklist/src/state/app_state.dart';
import 'package:checklist/src/sync/checklist_sync_coordinator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final home = starterChecklists().first;
  final id = home.id;
  late AppState state;
  Checklist current() => state.checklistById(id);
  setUp(() => state = AppState.initialForTesting([home]));

  test(
    'a correction revises one dated record, preserving the previous check',
    () async {
      for (final item in home.items) {
        await state.toggleItem(id, item.id);
      }
      final first = current().records.single;
      await state.openForUse(id);
      expect(current().checkedCount, 0);
      expect(current().run.id, isNot(first.runId));
      for (final item in home.items) {
        await state.toggleItem(id, item.id);
      }
      await state.toggleItem(id, home.items.first.id);
      expect(current().records, [first]);
      await state.toggleItem(id, home.items.first.id);
      expect(current().records.length, 2);
      expect(current().records.first, first);
      await state.addToFutureChecks(id, 'Water');
      final saved = Checklist.fromJson(
        jsonDecode(jsonEncode(current().toJson())) as Map<String, dynamic>,
      );
      expect(
        saved.records.last.items.map((i) => i.label),
        isNot(contains('Water')),
      );
      expect(saved.runItems, hasLength(4));
      expect(saved.items, hasLength(5));
    },
  );

  test(
    'one-time additions can be renamed, kept and removed without stale ticks',
    () async {
      final runId = current().run.id;
      await state.saveRunItem(id, runId: runId, label: 'Gift', keep: false);
      final key = current().runItems.last.id;
      await state.toggleItem(id, key);
      await state.saveRunItem(
        id,
        runId: runId,
        label: 'Parcel',
        itemId: key,
        keep: true,
      );
      expect(current().items.last.id, key);
      expect(current().checkedCount, 0);
      expect(current().run.temporaryIds, isEmpty);
      await state.saveRunItem(
        id,
        runId: runId,
        label: 'Parcel',
        itemId: key,
        keep: false,
      );
      expect(current().items, hasLength(4));
      expect(current().runItems, hasLength(5));
      await state.saveRunItem(
        id,
        runId: runId,
        label: 'Parcel',
        itemId: key,
        keep: false,
        remove: true,
      );
      expect(current().runItems, hasLength(4));
      expect(current().run.addedIds, isEmpty);
      expect(
        await state.saveRunItem(id, runId: runId, label: '  Keys ', keep: true),
        isFalse,
      );
    },
  );

  test(
    'restart undo restores extras and ticks only while the replacement is untouched',
    () async {
      await state.toggleItem(id, home.items.first.id);
      await state.saveRunItem(
        id,
        runId: current().run.id,
        label: 'Gift',
        keep: false,
      );
      final previous = current().run;
      await state.startOver(id);
      await state.undoRestart(id, previous, current().run.id);
      expect(current().runItems.last.label, 'Gift');
      expect(current().run.id, isNot(previous.id));
      expect(current().checkedCount, 1);
      await state.startOver(id);
      await state.toggleItem(id, home.items.last.id);
      await state.undoRestart(id, previous, current().run.id);
      expect(current().runItems.length, 4);
      expect(current().run.checkedItemIds, {home.items.last.id});
    },
  );

  test(
    'Watch can work offline across a reset and cannot replay earlier runs',
    () async {
      final first = home.items.first.id;
      final t = DateTime.now();
      final previous = current().run.id;
      await state.setItemChecked(id, first, true, changedAt: t);
      expect(
        await state.resetChecklistFromWatch(
          id,
          runId: previous,
          nextRunId: 'watch-run',
          changedAt: t.add(const Duration(seconds: 1)),
        ),
        isTrue,
      );
      final later = t.add(const Duration(seconds: 3));
      expect(
        await state.setItemChecked(
          id,
          first,
          true,
          changedAt: later,
          runId: previous,
          rejectStaleChange: true,
        ),
        isFalse,
      );
      expect(
        await state.setItemChecked(
          id,
          first,
          true,
          changedAt: later,
          runId: 'watch-run',
          rejectStaleChange: true,
        ),
        isTrue,
      );
      expect(
        await state.setItemChecked(
          id,
          first,
          false,
          changedAt: t.add(const Duration(seconds: 2)),
          runId: 'watch-run',
          rejectStaleChange: true,
        ),
        isFalse,
      );
      expect(
        await state.resetChecklistFromWatch(
          id,
          runId: previous,
          nextRunId: 'watch-run',
          changedAt: t.add(const Duration(seconds: 1)),
        ),
        isTrue,
      );
      expect(current().checkedCount, 1);
    },
  );

  test('old history retains dates without making up step details', () async {
    final date = DateTime.utc(2025);
    final raw = home.toJson();
    raw['run'] = {
      'checkedItemIds': [home.items.first.id],
      'updatedAt': date.toIso8601String(),
      'completedAt': null,
    };
    raw['completionHistory'] = [date.toIso8601String()];
    final restored = Checklist.fromJson(raw);
    expect(restored.records.single.items, isEmpty);
    expect(restored.completionHistory, [date]);
    expect(restored.checkedCount, 1);
    final merged = restored.withDefinition(
      title: 'Trip',
      actionLabel: 'go',
      items: const [ChecklistItem(id: 'new', label: 'Coat')],
    );
    expect(merged.runTitle, home.title);
    expect(merged.runItems.length, 4);
    expect(merged.checkedCount, 1);
    expect(merged.items.single.label, 'Coat');
  });

  test(
    'replaying and dismissing the example preserves a personalized list',
    () async {
      await state.toggleItem(id, home.items.last.id);
      final before = current();
      await state.replayOnboarding();
      expect(current().checkedCount, 0);
      await state.handleChecklistOpened(id);
      await state.toggleItem(id, home.items.first.id);
      expect(state.deviceLibrary.single, before);
      await state.dismissPractice();
      expect(current(), before);
    },
  );

  test(
    'cloud definitions exclude temporary additions, run state and history',
    () async {
      await state.saveRunItem(
        id,
        runId: current().run.id,
        label: 'Gift',
        keep: false,
      );
      await state.saveRunItem(
        id,
        runId: current().run.id,
        label: 'Back door',
        keep: true,
      );
      for (final item in current().runItems) {
        await state.toggleItem(id, item.id);
      }
      final json = ChecklistSyncEnvelope.fromChecklists([
        current(),
      ], DateTime.now()).toJsonString();
      for (final local in [
        'Gift',
        'checkedItemIds',
        'completionHistory',
        current().run.id,
      ]) {
        expect(json, isNot(contains(local)));
      }
      expect(json, contains('Back door'));
    },
  );

  test(
    'serialized saves survive relaunch and recover the previous copy after corruption',
    () async {
      final dir = await Directory.systemTemp.createTemp('allcheck-test-');
      addTearDown(() => dir.delete(recursive: true));
      final repo = ChecklistRepository.forTesting(dir.path);
      await repo.saveAll([home]);
      await state.saveRunItem(
        id,
        runId: current().run.id,
        label: 'Gift',
        keep: false,
      );
      final partial = current();
      await state.toggleItem(id, home.items.first.id);
      await Future.wait([
        repo.saveAll([partial]),
        repo.saveAll([current()]),
      ]);
      Future<AppState> relaunch() => AppState.bootstrap(
        repository: ChecklistRepository.forTesting(dir.path),
        preferencesRepository: AppPreferencesRepository.inMemory(),
      );
      expect((await relaunch()).checklistById(id).checkedCount, 1);
      await File('${dir.path}/checklists.json').writeAsString('[{"id":');
      final recovered = (await relaunch()).checklistById(id);
      expect(recovered.runItems.last.label, 'Gift');
      expect(recovered.checkedCount, 0);
      expect((await repo.loadAll()).single.run.id, partial.run.id);
    },
  );

  test(
    'renaming and reordering keeps identity but cannot recheck the current run',
    () async {
      await state.toggleItem(id, home.items.first.id);
      final ids = home.items.reversed.map((i) => i.id).toList();
      await state.updateChecklist(
        checklistId: id,
        title: 'Trip',
        actionLabel: '',
        itemLabels: ['Buds', 'Phone', 'Wallet', 'Keys'],
        itemIds: ids,
      );
      expect(current().items.map((i) => i.id), ids);
      expect(current().runItems.first.label, 'Keys');
      expect(current().runTitle, home.title);
      expect(current().checkedCount, 1);
      await state.startOver(id);
      expect(current().runTitle, 'Trip');
      expect(current().runItems.first.label, 'Buds');
      expect(current().checkedCount, 0);
    },
  );
}
