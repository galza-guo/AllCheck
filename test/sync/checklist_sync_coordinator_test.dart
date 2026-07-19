import 'package:checklist/src/data/app_preferences_repository.dart';
import 'package:checklist/src/data/checklist_repository.dart';
import 'package:checklist/src/data/starter_checklists.dart';
import 'package:checklist/src/models/checklist.dart';
import 'package:checklist/src/models/checklist_item.dart';
import 'package:checklist/src/models/checklist_run.dart';
import 'package:checklist/src/models/onboarding_progress.dart';
import 'package:checklist/src/state/app_state.dart';
import 'package:checklist/src/sync/checklist_sync_coordinator.dart';
import 'package:checklist/src/sync/cloud_checklist_store.dart';
import 'package:checklist/src/sync/sync_metadata_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('fresh install replaces starter data with the iCloud library', () async {
    final remoteChecklist = _checklist(
      id: 'remote',
      title: 'From iCloud',
      labels: const ['One'],
    );
    final store = _FakeCloudStore(
      payload: ChecklistSyncEnvelope.fromChecklists([
        remoteChecklist,
      ], DateTime.utc(2026, 7, 18)).toJsonString(),
    );
    final coordinator = ChecklistSyncCoordinator(
      cloudStore: store,
      metadataRepository: SyncMetadataRepository.inMemory(),
      clock: () => DateTime.utc(2026, 7, 19),
    );

    final result = await coordinator.synchronize(
      starterChecklists(),
      freshInstall: true,
    );

    expect(result.map((item) => item.id), ['remote']);
    expect(result.single.title, 'From iCloud');
    expect(coordinator.state, ChecklistSyncState.synced);
  });

  test('newer iCloud definition preserves local run state', () async {
    final oldChecklist = _checklist(
      id: 'packing',
      title: 'Packing',
      labels: const ['Keys', 'Wallet'],
      checkedLabels: const ['Keys'],
    );
    final remoteChecklist = _checklist(
      id: 'packing',
      title: 'Travel packing',
      labels: const ['Keys', 'Passport'],
    );
    final oldEnvelope = ChecklistSyncEnvelope.fromChecklists([
      oldChecklist,
    ], DateTime.utc(2026, 7, 17));
    final remoteEnvelope = ChecklistSyncEnvelope.fromChecklists([
      remoteChecklist,
    ], DateTime.utc(2026, 7, 18));
    final coordinator = ChecklistSyncCoordinator(
      cloudStore: _FakeCloudStore(payload: remoteEnvelope.toJsonString()),
      metadataRepository: SyncMetadataRepository.inMemory(
        oldEnvelope.toJsonString(),
      ),
      clock: () => DateTime.utc(2026, 7, 19),
    );

    final result = await coordinator.synchronize([
      oldChecklist,
    ], freshInstall: false);

    expect(result.single.title, 'Travel packing');
    expect(result.single.items.map((item) => item.label), ['Keys', 'Passport']);
    expect(result.single.run.checkedItemIds, {'packing-Keys'});
  });

  test(
    'local definition edits merge with checklists added on another device',
    () async {
      final original = _checklist(
        id: 'local',
        title: 'Original',
        labels: const ['One'],
      );
      final edited = _checklist(
        id: 'local',
        title: 'Edited locally',
        labels: const ['One'],
      );
      final remoteAddition = _checklist(
        id: 'remote',
        title: 'Added remotely',
        labels: const ['Two'],
      );
      final oldEnvelope = ChecklistSyncEnvelope.fromChecklists([
        original,
      ], DateTime.utc(2026, 7, 16));
      final remoteEnvelope = ChecklistSyncEnvelope.fromChecklists([
        original,
        remoteAddition,
      ], DateTime.utc(2026, 7, 17));
      final store = _FakeCloudStore(payload: remoteEnvelope.toJsonString());
      final coordinator = ChecklistSyncCoordinator(
        cloudStore: store,
        metadataRepository: SyncMetadataRepository.inMemory(
          oldEnvelope.toJsonString(),
        ),
        clock: () => DateTime.utc(2026, 7, 19),
      );

      final result = await coordinator.synchronize([
        edited,
      ], freshInstall: false);

      expect(result.map((item) => item.id).toSet(), {'local', 'remote'});
      expect(
        result.firstWhere((item) => item.id == 'local').title,
        'Edited locally',
      );
      expect(store.saveCount, 1);
    },
  );

  test(
    'offline deletion is retained and wins over an older cloud copy',
    () async {
      final checklist = _checklist(
        id: 'delete-me',
        title: 'Delete me',
        labels: const ['One'],
      );
      final oldEnvelope = ChecklistSyncEnvelope.fromChecklists([
        checklist,
      ], DateTime.utc(2026, 7, 16));
      final remoteEnvelope = ChecklistSyncEnvelope.fromChecklists([
        checklist,
      ], DateTime.utc(2026, 7, 17));
      final store = _FakeCloudStore(payload: remoteEnvelope.toJsonString());
      final coordinator = ChecklistSyncCoordinator(
        cloudStore: store,
        metadataRepository: SyncMetadataRepository.inMemory(
          oldEnvelope.toJsonString(),
        ),
        clock: () => DateTime.utc(2026, 7, 19),
      );

      final result = await coordinator.synchronize(
        const <Checklist>[],
        freshInstall: false,
      );

      expect(result, isEmpty);
      final saved = ChecklistSyncEnvelope.fromJsonString(store.payload!);
      expect(saved.tombstones, contains('delete-me'));
    },
  );

  test(
    'a save race is merged and retried instead of overwriting iCloud',
    () async {
      final original = _checklist(
        id: 'local',
        title: 'Original',
        labels: const ['One'],
      );
      final edited = _checklist(
        id: 'local',
        title: 'Edited locally',
        labels: const ['One'],
      );
      final remoteAddition = _checklist(
        id: 'remote',
        title: 'Arrived during save',
        labels: const ['Two'],
      );
      final oldEnvelope = ChecklistSyncEnvelope.fromChecklists([
        original,
      ], DateTime.utc(2026, 7, 16));
      final racingEnvelope = ChecklistSyncEnvelope.fromChecklists([
        original,
        remoteAddition,
      ], DateTime.utc(2026, 7, 18));
      final store = _FakeCloudStore(
        payload: oldEnvelope.toJsonString(),
        conflictPayload: racingEnvelope.toJsonString(),
      );
      final coordinator = ChecklistSyncCoordinator(
        cloudStore: store,
        metadataRepository: SyncMetadataRepository.inMemory(
          oldEnvelope.toJsonString(),
        ),
        clock: () => DateTime.utc(2026, 7, 19),
      );

      final result = await coordinator.synchronize([
        edited,
      ], freshInstall: false);

      expect(result.map((item) => item.id).toSet(), {'local', 'remote'});
      expect(
        result.firstWhere((item) => item.id == 'local').title,
        'Edited locally',
      );
      expect(store.saveCount, 2);
    },
  );

  test('missing iCloud account keeps local checklists available', () async {
    final checklist = _checklist(
      id: 'local',
      title: 'Local only',
      labels: const ['One'],
    );
    final coordinator = ChecklistSyncCoordinator(
      cloudStore: _FakeCloudStore(status: CloudAccountStatus.noAccount),
      metadataRepository: SyncMetadataRepository.inMemory(),
      clock: () => DateTime.utc(2026, 7, 19),
    );

    final result = await coordinator.synchronize([
      checklist,
    ], freshInstall: false);

    expect(result.single.title, 'Local only');
    expect(coordinator.state, ChecklistSyncState.unavailable);
    expect(coordinator.accountStatus, CloudAccountStatus.noAccount);
  });

  test(
    'first iCloud pull cannot leave onboarding stuck on removed starter data',
    () async {
      final remoteChecklist = _checklist(
        id: 'remote',
        title: 'From iCloud',
        labels: const ['One'],
      );
      final store = _FakeCloudStore(
        payload: ChecklistSyncEnvelope.fromChecklists([
          remoteChecklist,
        ], DateTime.utc(2026, 7, 18)).toJsonString(),
      );
      final coordinator = ChecklistSyncCoordinator(
        cloudStore: store,
        metadataRepository: SyncMetadataRepository.inMemory(),
        clock: () => DateTime.utc(2026, 7, 19),
      );
      final state = await AppState.bootstrap(
        repository: ChecklistRepository.inMemory(),
        preferencesRepository: AppPreferencesRepository.inMemory(
          OnboardingProgress.firstLaunch,
        ),
        syncCoordinator: coordinator,
      );

      await state.syncNow();

      expect(state.checklists.map((item) => item.id), ['remote']);
      expect(state.isOnboardingActive, isFalse);
    },
  );
}

Checklist _checklist({
  required String id,
  required String title,
  required List<String> labels,
  List<String> checkedLabels = const <String>[],
}) {
  final items = [
    for (final label in labels) ChecklistItem(id: '$id-$label', label: label),
  ];
  return Checklist(
    id: id,
    title: title,
    actionLabel: title.toLowerCase(),
    items: items,
    run: ChecklistRun(
      checkedItemIds: {
        for (final item in items)
          if (checkedLabels.contains(item.label)) item.id,
      },
      updatedAt: DateTime.utc(2026, 7, 15),
    ),
  );
}

class _FakeCloudStore implements CloudChecklistStore {
  _FakeCloudStore({
    this.status = CloudAccountStatus.available,
    this.payload,
    this.conflictPayload,
  });

  final CloudAccountStatus status;
  String? payload;
  String? conflictPayload;
  int saveCount = 0;

  @override
  Future<CloudAccountStatus> accountStatus() async => status;

  @override
  Future<String?> fetchLibrary() async => payload;

  @override
  Future<CloudSaveResult> saveLibrary(
    String payload, {
    String? expectedPayload,
  }) async {
    saveCount += 1;
    if (conflictPayload case final serverPayload?) {
      conflictPayload = null;
      this.payload = serverPayload;
      return CloudSaveResult(saved: false, serverPayload: serverPayload);
    }
    this.payload = payload;
    return const CloudSaveResult(saved: true);
  }
}
