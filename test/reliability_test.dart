import 'dart:async';
import 'package:checklist/src/app.dart';
import 'package:checklist/src/data/app_preferences_repository.dart';
import 'package:checklist/src/data/checklist_repository.dart';
import 'package:checklist/src/data/starter_checklists.dart';
import 'package:checklist/src/models/checklist_item.dart';
import 'package:checklist/src/models/onboarding_progress.dart';
import 'package:checklist/src/notifications/checklist_reminder_scheduler.dart';
import 'package:checklist/src/screens/run_screen.dart';
import 'package:checklist/src/state/app_state.dart';
import 'package:checklist/src/sync/cloud_checklist_store.dart';
import 'package:checklist/src/sync/checklist_sync_coordinator.dart';
import 'package:checklist/src/sync/sync_metadata_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class SimulatedCloud implements CloudChecklistStore {
  String? payload;
  int attempts = 0;
  int reads = 0;
  bool conflict = false;
  CloudAccountStatus status = CloudAccountStatus.available;
  final readStarted = Completer<void>();
  Completer<void>? delay;
  @override
  Future<CloudAccountStatus> accountStatus() async => status;
  @override
  Future<String?> fetchLibrary() async {
    reads++;
    if (!readStarted.isCompleted) readStarted.complete();
    await delay?.future;
    return payload;
  }

  @override
  Future<CloudSaveResult> saveLibrary(
    String data, {
    String? expectedPayload,
  }) async {
    attempts++;
    if (conflict) return CloudSaveResult(saved: false, serverPayload: payload);
    payload = data;
    return const CloudSaveResult(saved: true);
  }
}

ChecklistSyncCoordinator coordinator(SimulatedCloud cloud) =>
    ChecklistSyncCoordinator(
      cloudStore: cloud,
      metadataRepository: SyncMetadataRepository.inMemory(),
    );
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final home = starterChecklists().first;
  final id = home.id;
  test('taps, one-time items and resets do not start cloud requests', () async {
    final cloud = SimulatedCloud();
    final s = await AppState.bootstrap(
      repository: ChecklistRepository.inMemory([home]),
      preferencesRepository: AppPreferencesRepository.inMemory(),
      syncCoordinator: coordinator(cloud),
    );
    await s.toggleItem(id, home.items.first.id);
    await s.saveRunItem(
      id,
      runId: s.checklistById(id).run.id,
      label: 'Gift',
      keep: false,
    );
    await s.startOver(id);
    await Future<void>.delayed(Duration.zero);
    expect(cloud.reads, 0);
    await s.saveRunItem(
      id,
      runId: s.checklistById(id).run.id,
      label: 'Back door',
      keep: true,
    );
    await cloud.readStarted.future;
    await Future<void>.delayed(Duration.zero);
    expect(cloud.payload, contains('Back door'));
    expect(cloud.payload, isNot(contains('Gift')));
  });
  test('reordering starter lists can sync after first contact', () async {
    final cloud = SimulatedCloud();
    final c = coordinator(cloud);
    final lists = starterChecklists();
    await c.synchronize(lists, freshInstall: true);
    final next = await c.synchronize(
      lists.reversed.toList(),
      freshInstall: false,
    );
    expect(next.map((c) => c.id), lists.reversed.map((c) => c.id));
  });

  testWidgets(
    'reminder starts a clean run after completion and keeps its date',
    (tester) async {
      final s = AppState.initialForTesting([home]);
      final when = DateTime.now().subtract(const Duration(days: 1));
      for (final i in home.items) {
        await s.setItemChecked(id, i.id, true, changedAt: when);
      }
      final taps = ReminderTapController()..selectChecklist(id);
      await tester.pumpWidget(
        ChecklistApp(appState: s, reminderTapController: taps),
      );
      await tester.pumpAndSettle();
      expect(find.byType(RunScreen), findsOneWidget);
      final text = tester
          .widget<Text>(find.byKey(const ValueKey('run-verdict')))
          .textSpan!
          .toPlainText();
      expect(text, 'Not ready to leave home');
      expect(s.checklistById(id).checkedCount, 0);
      expect(s.checklistById(id).completionHistory, [when]);
      expect(s.checklistById(id).run.completedAt, isNull);
    },
  );
  testWidgets('an interrupted tutorial cannot block the next launch', (
    tester,
  ) async {
    final repo = ChecklistRepository.inMemory([home]);
    final prefs = AppPreferencesRepository.inMemory(
      const OnboardingProgress(
        hasSeenOnboarding: false,
        step: OnboardingStep.checkFirstItem,
        hasShownLibraryPrompt: false,
      ),
    );
    Future<AppState> boot() =>
        AppState.bootstrap(repository: repo, preferencesRepository: prefs);

    final s = await boot();
    await tester.pumpWidget(ChecklistApp(appState: s));
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('Start by checking one item.'), findsNothing);
    expect(find.byType(RunScreen), findsNothing);
    expect(s.onboardingAllowsChecklistOpen(id), isTrue);
    await tester.tap(find.text('Leave Home'));
    await tester.pumpAndSettle();
    expect(find.byType(RunScreen), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
  test('practice never writes to completion history', () async {
    final s = AppState.initialForTesting([
      home,
    ], onboardingProgress: OnboardingProgress.firstLaunch);
    await s.handleChecklistOpened(id);
    await s.toggleItem(id, home.items.first.id);
    await s.toggleItem(id, home.items.first.id);
    for (final i in home.items) {
      await s.toggleItem(id, i.id);
    }
    await s.handleReadyStepAcknowledged();
    await s.startOver(id);
    expect(s.checklistById(id).completionCount, 0);
    expect(s.checklistById(id).checkedCount, 0);
  });
  test(
    'removing the last unchecked template step leaves the current run incomplete',
    () async {
      final s = AppState.initialForTesting([home]);
      for (final i in home.items.take(3)) {
        await s.toggleItem(id, i.id);
      }
      await s.updateChecklist(
        checklistId: id,
        title: home.title,
        actionLabel: home.actionLabel,
        itemLabels: home.items.take(3).map((i) => i.label).toList(),
      );
      final result = s.checklistById(id);
      expect(result.isReady, false);
      expect(result.remaining, 1);
      expect(result.completionCount, 0);
      expect(result.run.completedAt, isNull);
    },
  );
  test(
    'Watch uncheck of Keys survives a later phone tap on Headphones',
    () async {
      final s = AppState.initialForTesting([home]);
      // Match the bridge's rejectStaleChange flag. This exercises the phone's
      // decision, independent of the native Watch transport.
      final t = DateTime.utc(2026, 1, 2);
      for (final i in home.items.take(3)) {
        await s.setItemChecked(id, i.id, true, changedAt: t);
      }
      await s.setItemChecked(
        id,
        home.items.last.id,
        true,
        changedAt: t.add(const Duration(minutes: 2)),
      );
      final accepted = await s.setItemChecked(
        id,
        home.items.first.id,
        false,
        changedAt: t.add(const Duration(minutes: 1)),
        rejectStaleChange: true,
      );
      expect(accepted, true);
      expect(s.checklistById(id).isReady, false);
      expect(s.checklistById(id).records, isEmpty);
    },
  );
  test('local deletion during a cloud read survives synchronization', () async {
    final cloud = SimulatedCloud()
      ..delay = Completer<void>()
      ..payload = ChecklistSyncEnvelope.fromChecklists([
        home,
      ], DateTime.utc(2024)).toJsonString();
    final s = await AppState.bootstrap(
      repository: ChecklistRepository.inMemory([home]),
      preferencesRepository: AppPreferencesRepository.inMemory(
        OnboardingProgress.completed,
      ),
      syncCoordinator: coordinator(cloud),
    );
    final sync = s.syncNow();
    await cloud.readStarted.future;
    await s.deleteChecklist(id);
    expect(s.checklists, isEmpty);
    cloud.delay!.complete();
    await sync;
    expect(s.checklists, isEmpty);
    await s.syncNow();
    expect(
      ChecklistSyncEnvelope.fromJsonString(cloud.payload!).checklists,
      isEmpty,
    );
  });
  test('two failed writes leave sync in error', () async {
    final cloud = SimulatedCloud()
      ..conflict = true
      ..payload = ChecklistSyncEnvelope.fromChecklists([
        home,
      ], DateTime.utc(2024)).toJsonString();
    final c = coordinator(cloud);
    await c.synchronize([home.copyWith(title: 'New')], freshInstall: false);
    expect(cloud.attempts, 2);
    expect(cloud.payload!.contains('New'), false);
    expect(c.state, ChecklistSyncState.error);
    expect(c.lastSyncedAt, isNull);
  });
  test(
    'reconnecting after offline first launch preserves personalized starters',
    () async {
      final cloud = SimulatedCloud()
        ..status = CloudAccountStatus.noAccount
        ..payload = ChecklistSyncEnvelope.fromChecklists([
          home.copyWith(
            title: 'My personalized list',
            items: [
              ...home.items,
              const ChecklistItem(id: 'extra', label: 'Lock back door'),
            ],
          ),
        ], DateTime.utc(2024)).toJsonString();
      final c = coordinator(cloud);
      await c.synchronize([home], freshInstall: true);
      cloud.status = CloudAccountStatus.available;
      await c.synchronize([home], freshInstall: false);
      expect(cloud.payload!.contains('My personalized list'), true);
      expect(cloud.payload!.contains('Lock back door'), true);
      expect(cloud.payload!.contains('Leave Home'), false);
    },
  );
  test('deleting the last list persists across launch', () async {
    final repo = ChecklistRepository.inMemory([home]);
    final prefs = AppPreferencesRepository.inMemory(
      OnboardingProgress.completed,
    );
    final s = await AppState.bootstrap(
      repository: repo,
      preferencesRepository: prefs,
    );
    await s.deleteChecklist(id);
    expect(
      (await AppState.bootstrap(
        repository: repo,
        preferencesRepository: prefs,
      )).checklists,
      isEmpty,
    );
  });
}
