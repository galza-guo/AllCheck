import 'package:flutter/material.dart';

import 'src/app.dart';
import 'src/checklist_shortcuts.dart';
import 'src/l10n.dart';
import 'src/notifications/checklist_reminder_scheduler.dart';
import 'src/state/app_state.dart';
import 'src/sync/checklist_sync_coordinator.dart';
import 'src/watch/watch_connectivity_bridge.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final reminderTapController = ReminderTapController();
  final localizations = resolveAppLocalizations(
    WidgetsBinding.instance.platformDispatcher.locale,
  );
  final reminderScheduler = LocalChecklistReminderScheduler(
    tapController: reminderTapController,
    localizations: localizations,
  );
  try {
    await reminderScheduler.initialize();
  } catch (_) {
    // The checklist app remains usable if notifications are unavailable.
  }
  final syncCoordinator = await ChecklistSyncCoordinator.create();
  final appState = await AppState.bootstrap(
    reminderScheduler: reminderScheduler,
    syncCoordinator: syncCoordinator,
  );
  await ChecklistShortcuts(
    appState,
    reminderTapController.selectChecklist,
  ).initialize();
  final watchConnectivityBridge = WatchConnectivityBridge(appState: appState);
  await watchConnectivityBridge.initialize();
  await reminderScheduler.restoreAll(appState.checklists);
  runApp(
    MyApp(appState: appState, reminderTapController: reminderTapController),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({
    super.key,
    required this.appState,
    required this.reminderTapController,
  });

  final AppState appState;
  final ReminderTapController reminderTapController;

  @override
  Widget build(BuildContext context) {
    return ChecklistApp(
      appState: appState,
      reminderTapController: reminderTapController,
    );
  }
}
