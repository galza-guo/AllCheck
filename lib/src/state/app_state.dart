import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../data/app_preferences_repository.dart';
import '../data/checklist_repository.dart';
import '../data/starter_checklists.dart';
import '../l10n.dart';
import '../../l10n/app_localizations.dart';
import '../models/app_settings.dart';
import '../models/checklist.dart';
import '../models/checklist_item.dart';
import '../models/checklist_reminder.dart';
import '../models/checklist_run.dart';
import '../models/onboarding_progress.dart';
import '../notifications/checklist_reminder_scheduler.dart';
import '../sync/checklist_sync_coordinator.dart';
import '../sync/cloud_checklist_store.dart';

class AppState extends ChangeNotifier {
  AppState({
    required ChecklistRepository repository,
    required AppPreferencesRepository preferencesRepository,
    required List<Checklist> checklists,
    required OnboardingProgress onboardingProgress,
    ChecklistReminderScheduler reminderScheduler =
        const NoopChecklistReminderScheduler(),
    ChecklistSyncCoordinator? syncCoordinator,
    bool freshInstall = false,
    this.localeMode = AppLocaleMode.system,
    this.hiddenResetMode = HiddenResetMode.auto,
  }) : _repository = repository,
       _preferencesRepository = preferencesRepository,
       _reminderScheduler = reminderScheduler,
       _syncCoordinator = syncCoordinator,
       _needsInitialCloudMerge = freshInstall,
       _checklists = List<Checklist>.from(checklists),
       _onboardingProgress = _normalizedOnboardingProgress(
         checklists: checklists,
         onboardingProgress: onboardingProgress,
       ) {
    _syncCoordinator?.addListener(_handleSyncStateChanged);
  }

  final ChecklistRepository _repository;
  final AppPreferencesRepository _preferencesRepository;
  final ChecklistReminderScheduler _reminderScheduler;
  final ChecklistSyncCoordinator? _syncCoordinator;
  final List<Checklist> _checklists;
  bool _needsInitialCloudMerge;
  bool _syncInProgress = false;
  bool _syncRequested = false;
  OnboardingProgress _onboardingProgress;
  AppLocaleMode localeMode;
  HiddenResetMode hiddenResetMode;
  int _idCounter = 0;

  static const _onboardingChecklistId = 'leave-home';

  static OnboardingProgress _normalizedOnboardingProgress({
    required List<Checklist> checklists,
    required OnboardingProgress onboardingProgress,
  }) {
    if (onboardingProgress.hasSeenOnboarding) {
      return onboardingProgress;
    }

    final hasUsableOnboardingChecklist = checklists.any(
      (checklist) =>
          checklist.id == _onboardingChecklistId && checklist.items.isNotEmpty,
    );
    if (hasUsableOnboardingChecklist) {
      return onboardingProgress;
    }

    return OnboardingProgress.completed;
  }

  static Future<AppState> bootstrap({
    ChecklistRepository? repository,
    AppPreferencesRepository? preferencesRepository,
    ChecklistReminderScheduler reminderScheduler =
        const NoopChecklistReminderScheduler(),
    ChecklistSyncCoordinator? syncCoordinator,
  }) async {
    final resolvedRepository = repository ?? await ChecklistRepository.create();
    final resolvedPreferencesRepository =
        preferencesRepository ?? await AppPreferencesRepository.create();
    final storedChecklists = await resolvedRepository.loadAll();
    final preferences = await resolvedPreferencesRepository.loadPreferences();
    final onboardingProgress = preferences.onboardingProgress;
    final initialChecklists = storedChecklists.isEmpty
        ? starterChecklists(
            resolveAppLocalizations(
              preferences.locale ?? PlatformDispatcher.instance.locale,
            ),
          )
        : storedChecklists;
    final normalizedOnboardingProgress = _normalizedOnboardingProgress(
      checklists: initialChecklists,
      onboardingProgress: onboardingProgress,
    );

    if (storedChecklists.isEmpty) {
      await resolvedRepository.saveAll(initialChecklists);
    }

    if (normalizedOnboardingProgress != onboardingProgress) {
      await resolvedPreferencesRepository.savePreferences(
        preferences.copyWith(onboardingProgress: normalizedOnboardingProgress),
      );
    }

    return AppState(
      repository: resolvedRepository,
      preferencesRepository: resolvedPreferencesRepository,
      checklists: initialChecklists,
      onboardingProgress: normalizedOnboardingProgress,
      reminderScheduler: reminderScheduler,
      syncCoordinator: syncCoordinator,
      freshInstall: storedChecklists.isEmpty,
      localeMode: preferences.localeMode,
      hiddenResetMode: preferences.hiddenResetMode,
    );
  }

  factory AppState.initialForTesting(
    List<Checklist> checklists, {
    AppPreferencesRepository? preferencesRepository,
    OnboardingProgress onboardingProgress = OnboardingProgress.completed,
    AppLocaleMode localeMode = AppLocaleMode.system,
    HiddenResetMode hiddenResetMode = HiddenResetMode.auto,
    ChecklistReminderScheduler reminderScheduler =
        const NoopChecklistReminderScheduler(),
  }) {
    final normalizedOnboardingProgress = _normalizedOnboardingProgress(
      checklists: checklists,
      onboardingProgress: onboardingProgress,
    );
    return AppState(
      repository: ChecklistRepository.inMemory(checklists),
      preferencesRepository:
          preferencesRepository ??
          AppPreferencesRepository.inMemory(
            AppPreferences(
              onboardingProgress: normalizedOnboardingProgress,
              localeMode: localeMode,
              hiddenResetMode: hiddenResetMode,
            ),
          ),
      checklists: checklists,
      onboardingProgress: normalizedOnboardingProgress,
      reminderScheduler: reminderScheduler,
      localeMode: localeMode,
      hiddenResetMode: hiddenResetMode,
    );
  }

  List<Checklist> get checklists => List<Checklist>.unmodifiable(_checklists);

  ChecklistSyncState get syncState =>
      _syncCoordinator?.state ?? ChecklistSyncState.idle;

  CloudAccountStatus get cloudAccountStatus =>
      _syncCoordinator?.accountStatus ?? CloudAccountStatus.unsupported;

  DateTime? get lastSyncedAt => _syncCoordinator?.lastSyncedAt;

  Locale? get locale {
    return switch (localeMode) {
      AppLocaleMode.system => null,
      AppLocaleMode.english => const Locale('en'),
      AppLocaleMode.chinese => const Locale('zh'),
      AppLocaleMode.japanese => const Locale('ja'),
      AppLocaleMode.korean => const Locale('ko'),
    };
  }

  bool get isOnboardingActive => !_onboardingProgress.hasSeenOnboarding;

  OnboardingStep get onboardingStep => _onboardingProgress.step;

  bool onboardingAllowsChecklistOpen(String checklistId) {
    if (!isOnboardingActive) {
      return true;
    }

    return onboardingStep == OnboardingStep.welcome &&
        checklistId == _onboardingChecklistId;
  }

  bool onboardingAllowsItemTap(String checklistId, String itemId) {
    if (!isOnboardingActive) {
      return true;
    }

    if (checklistId != _onboardingChecklistId) {
      return false;
    }

    final firstItemId = _firstOnboardingItemId;
    return switch (onboardingStep) {
      OnboardingStep.checkFirstItem => itemId == firstItemId,
      OnboardingStep.uncheckFirstItem => itemId == firstItemId,
      OnboardingStep.finishChecklist => true,
      _ => false,
    };
  }

  bool get onboardingAllowsReset =>
      !isOnboardingActive || onboardingStep == OnboardingStep.resetChecklist;

  bool get onboardingShowsLibraryFab =>
      !isOnboardingActive || onboardingStep == OnboardingStep.createChecklist;

  Checklist checklistById(String checklistId) {
    return _checklists.firstWhere((checklist) => checklist.id == checklistId);
  }

  double progressFor(String checklistId) {
    final checklist = checklistById(checklistId);
    if (checklist.items.isEmpty) {
      return 0;
    }

    return checklist.checkedCount / checklist.items.length;
  }

  String progressLabelFor(String checklistId, AppLocalizations l10n) {
    final checklist = checklistById(checklistId);
    return l10n.progressLabel(checklist.checkedCount, checklist.items.length);
  }

  String verdictFor(String checklistId, AppLocalizations l10n) {
    final checklist = checklistById(checklistId);
    return checklist.isReady
        ? l10n.readyTo(checklist.actionLabel)
        : l10n.notReadyTo(checklist.actionLabel);
  }

  String stateLabelFor(String checklistId, AppLocalizations l10n) {
    final checklist = checklistById(checklistId);
    if (checklist.isReady) {
      return l10n.ready;
    }

    if (checklist.checkedCount == 0) {
      return l10n.stateUntouched;
    }

    return l10n.stateInProgress;
  }

  bool isItemChecked(String checklistId, String itemId) {
    return checklistById(checklistId).run.checkedItemIds.contains(itemId);
  }

  Future<void> handleChecklistOpened(String checklistId) async {
    if (onboardingStep != OnboardingStep.welcome ||
        checklistId != _onboardingChecklistId) {
      return;
    }

    await _setOnboardingProgress(
      _onboardingProgress.copyWith(step: OnboardingStep.checkFirstItem),
    );
  }

  Future<void> toggleItem(String checklistId, String itemId) async {
    final checklist = checklistById(checklistId);
    await setItemChecked(
      checklistId,
      itemId,
      !checklist.run.checkedItemIds.contains(itemId),
    );
  }

  Future<bool> setItemChecked(
    String checklistId,
    String itemId,
    bool isChecked, {
    DateTime? changedAt,
    bool rejectStaleChange = false,
  }) async {
    if (!onboardingAllowsItemTap(checklistId, itemId)) {
      return false;
    }

    final checklistIndex = _checklists.indexWhere(
      (candidate) => candidate.id == checklistId,
    );
    if (checklistIndex == -1) {
      return false;
    }

    final checklist = _checklists[checklistIndex];
    if (!checklist.items.any((item) => item.id == itemId)) {
      return false;
    }

    final effectiveChangedAt = changedAt ?? DateTime.now();
    if (rejectStaleChange &&
        effectiveChangedAt.isBefore(checklist.run.updatedAt)) {
      return false;
    }

    final wasChecked = checklist.run.checkedItemIds.contains(itemId);
    if (wasChecked == isChecked) {
      return true;
    }

    final nextCheckedIds = Set<String>.from(checklist.run.checkedItemIds);
    if (isChecked) {
      nextCheckedIds.add(itemId);
    } else {
      nextCheckedIds.remove(itemId);
    }

    final completesCurrentRun =
        checklist.run.completedAt == null &&
        checklist.items.isNotEmpty &&
        nextCheckedIds.length == checklist.items.length;
    final updatedChecklist = checklist.copyWith(
      run: ChecklistRun(
        checkedItemIds: nextCheckedIds,
        updatedAt: effectiveChangedAt,
        completedAt: completesCurrentRun
            ? effectiveChangedAt
            : checklist.run.completedAt,
      ),
      completionHistory: completesCurrentRun
          ? <DateTime>[...checklist.completionHistory, effectiveChangedAt]
          : checklist.completionHistory,
    );
    _replaceChecklist(updatedChecklist);
    final didAdvanceOnboarding = _advanceOnboardingAfterToggle(
      checklistId: checklistId,
      itemId: itemId,
      updatedChecklist: updatedChecklist,
    );
    await _persist(saveChecklists: true, savePreferences: didAdvanceOnboarding);
    return true;
  }

  Future<void> startOver(String checklistId) async {
    if (!_allowsResetForChecklist(checklistId)) {
      return;
    }

    final checklist = checklistById(checklistId);
    final updatedChecklist = checklist.copyWith(run: _freshRun());
    _replaceChecklist(updatedChecklist);
    final didAdvanceOnboarding =
        onboardingStep == OnboardingStep.resetChecklist &&
        checklistId == _onboardingChecklistId;
    if (didAdvanceOnboarding) {
      _onboardingProgress = _onboardingProgress.copyWith(
        step: OnboardingStep.backToLibrary,
      );
    }

    await _persist(saveChecklists: true, savePreferences: didAdvanceOnboarding);
  }

  Future<bool> resetChecklistFromWatch(
    String checklistId, {
    DateTime? changedAt,
  }) async {
    if (!_allowsResetForChecklist(checklistId)) {
      return false;
    }

    final checklistIndex = _checklists.indexWhere(
      (candidate) => candidate.id == checklistId,
    );
    if (checklistIndex == -1) {
      return false;
    }

    final checklist = _checklists[checklistIndex];
    final effectiveChangedAt = changedAt ?? DateTime.now();
    if (effectiveChangedAt.isBefore(checklist.run.updatedAt)) {
      return false;
    }
    if (checklist.run.checkedItemIds.isEmpty) {
      return true;
    }

    _replaceChecklist(
      checklist.copyWith(
        run: ChecklistRun(
          checkedItemIds: const <String>{},
          updatedAt: effectiveChangedAt,
        ),
      ),
    );
    await _persist(saveChecklists: true);
    return true;
  }

  Future<void> handleReadyStepAcknowledged() async {
    if (onboardingStep != OnboardingStep.readyState) {
      return;
    }

    await _setOnboardingProgress(
      _onboardingProgress.copyWith(step: OnboardingStep.resetChecklist),
    );
  }

  Future<void> handleLibraryReturnShown() async {
    if (onboardingStep != OnboardingStep.backToLibrary) {
      return;
    }

    await _setOnboardingProgress(
      _onboardingProgress.copyWith(
        step: OnboardingStep.createChecklist,
        hasShownLibraryPrompt: true,
      ),
    );
  }

  Future<void> handleCreateChecklistOpened() async {
    if (onboardingStep != OnboardingStep.createChecklist) {
      return;
    }

    await _setOnboardingProgress(
      _onboardingProgress.copyWith(step: OnboardingStep.editorCompletion),
    );
  }

  Future<void> handleOnboardingCompleted() async {
    if (onboardingStep != OnboardingStep.editorCompletion) {
      return;
    }

    await _setOnboardingProgress(
      _onboardingProgress.copyWith(
        hasSeenOnboarding: true,
        step: OnboardingStep.complete,
        hasShownLibraryPrompt: true,
      ),
    );
  }

  Future<void> setLocaleMode(AppLocaleMode nextMode) async {
    if (localeMode == nextMode) {
      return;
    }

    localeMode = nextMode;
    await _persist(savePreferences: true);
  }

  Future<void> setHiddenResetMode(HiddenResetMode nextMode) async {
    if (hiddenResetMode == nextMode) {
      return;
    }

    hiddenResetMode = nextMode;
    await _persist(savePreferences: true);
  }

  Future<void> replayOnboarding() async {
    final checklistIndex = _checklists.indexWhere(
      (checklist) => checklist.id == _onboardingChecklistId,
    );
    final needsStarterRestore =
        checklistIndex == -1 || _checklists[checklistIndex].items.isEmpty;

    if (needsStarterRestore) {
      final starterChecklist = _starterOnboardingChecklist;
      if (checklistIndex == -1) {
        _checklists.insert(0, starterChecklist);
      } else {
        _checklists[checklistIndex] = starterChecklist;
      }
    }

    _onboardingProgress = OnboardingProgress.firstLaunch;
    await _persist(saveChecklists: needsStarterRestore, savePreferences: true);
  }

  Future<Checklist> createChecklist({
    required String title,
    required String actionLabel,
    required List<String> itemLabels,
  }) async {
    final checklist = Checklist(
      id: _newId('checklist'),
      title: title.trim(),
      actionLabel: actionLabel.trim(),
      items: _buildItems(itemLabels),
      run: _freshRun(),
    );
    _checklists.add(checklist);
    await _persist(saveChecklists: true);
    return checklist;
  }

  Future<void> updateChecklist({
    required String checklistId,
    required String title,
    required String actionLabel,
    required List<String> itemLabels,
  }) async {
    final checklist = checklistById(checklistId);
    final updatedItems = _buildItems(itemLabels);
    final preservedCheckedIds = _matchCheckedItemsByLabel(
      existingChecklist: checklist,
      updatedItems: updatedItems,
    );
    _replaceChecklist(
      checklist.copyWith(
        title: title.trim(),
        actionLabel: actionLabel.trim(),
        items: updatedItems,
        run: ChecklistRun(
          checkedItemIds: preservedCheckedIds,
          updatedAt: DateTime.now(),
          completedAt: checklist.run.completedAt,
        ),
      ),
    );
    await _persist(saveChecklists: true);
    final updatedChecklist = checklistById(checklistId);
    if (updatedChecklist.reminders.isNotEmpty) {
      try {
        await _reminderScheduler.replace(
          checklist,
          updatedChecklist,
          requestPermission: false,
        );
      } catch (_) {
        // The checklist edit is still safely stored if the OS rejects a reminder.
      }
    }
  }

  Future<bool> setReminders(
    String checklistId,
    List<ChecklistReminder> reminders,
  ) async {
    final previous = checklistById(checklistId);
    final next = previous.copyWith(reminders: reminders);
    _replaceChecklist(next);
    await _persist(saveChecklists: true);

    try {
      return await _reminderScheduler.replace(previous, next);
    } catch (_) {
      return false;
    }
  }

  Future<Checklist> duplicateChecklist(
    String checklistId, {
    required String duplicateTitle,
  }) async {
    final checklist = checklistById(checklistId);
    final sourceIndex = _checklists.indexWhere(
      (candidate) => candidate.id == checklistId,
    );
    final duplicate = Checklist(
      id: _newId('checklist'),
      title: duplicateTitle,
      actionLabel: checklist.actionLabel,
      items: [
        for (final item in checklist.items)
          ChecklistItem(id: _newId('item'), label: item.label),
      ],
      run: _freshRun(),
    );
    _checklists.insert(sourceIndex + 1, duplicate);
    await _persist(saveChecklists: true);
    return duplicate;
  }

  Future<void> deleteChecklist(String checklistId) async {
    final checklist = checklistById(checklistId);
    _checklists.removeWhere((checklist) => checklist.id == checklistId);
    await _persist(saveChecklists: true);
    try {
      await _reminderScheduler.cancel(checklist);
    } catch (_) {
      // Deletion remains complete even if the OS cancellation call fails.
    }
  }

  Future<void> reorderChecklists(int oldIndex, int newIndex) async {
    if (newIndex > oldIndex) {
      newIndex -= 1;
    }

    final checklist = _checklists.removeAt(oldIndex);
    _checklists.insert(newIndex, checklist);
    await _persist(saveChecklists: true);
  }

  Future<void> _persist({
    bool saveChecklists = false,
    bool savePreferences = false,
  }) async {
    if (saveChecklists) {
      await _repository.saveAll(_checklists);
    }

    if (savePreferences) {
      await _preferencesRepository.savePreferences(
        AppPreferences(
          onboardingProgress: _onboardingProgress,
          localeMode: localeMode,
          hiddenResetMode: hiddenResetMode,
        ),
      );
    }

    notifyListeners();
    if (saveChecklists) {
      unawaited(syncNow());
    }
  }

  Future<void> syncNow() async {
    final coordinator = _syncCoordinator;
    if (coordinator == null) {
      return;
    }
    if (_syncInProgress) {
      _syncRequested = true;
      return;
    }

    _syncInProgress = true;
    try {
      do {
        _syncRequested = false;
        final beforeSync = List<Checklist>.from(_checklists);
        final merged = await coordinator.synchronize(
          beforeSync,
          freshInstall: _needsInitialCloudMerge,
        );
        if (coordinator.state == ChecklistSyncState.synced) {
          _needsInitialCloudMerge = false;
          final reconciled = _reconcileSyncResult(
            beforeSync: beforeSync,
            synced: merged,
            current: _checklists,
          );
          _checklists
            ..clear()
            ..addAll(reconciled);
          await _repository.saveAll(_checklists);
          final normalizedOnboarding = _normalizedOnboardingProgress(
            checklists: _checklists,
            onboardingProgress: _onboardingProgress,
          );
          if (normalizedOnboarding != _onboardingProgress) {
            _onboardingProgress = normalizedOnboarding;
            await _preferencesRepository.savePreferences(
              AppPreferences(
                onboardingProgress: _onboardingProgress,
                localeMode: localeMode,
                hiddenResetMode: hiddenResetMode,
              ),
            );
          }
          notifyListeners();
        }
      } while (_syncRequested);
    } finally {
      _syncInProgress = false;
    }
  }

  void _handleSyncStateChanged() {
    notifyListeners();
  }

  List<Checklist> _reconcileSyncResult({
    required List<Checklist> beforeSync,
    required List<Checklist> synced,
    required List<Checklist> current,
  }) {
    final beforeById = {for (final item in beforeSync) item.id: item};
    final syncedById = {for (final item in synced) item.id: item};
    final currentById = {for (final item in current) item.id: item};
    final beforeOrder = beforeSync.map((item) => item.id).toList();
    final currentOrder = current.map((item) => item.id).toList();
    final orderChanged = !listEquals(beforeOrder, currentOrder);
    final result = <Checklist>[];

    Iterable<String> preferredOrder = orderChanged
        ? currentOrder
        : synced.map((item) => item.id);
    for (final id in preferredOrder) {
      final currentChecklist = currentById[id];
      final syncedChecklist = syncedById[id];
      final beforeChecklist = beforeById[id];
      final changedLocally =
          currentChecklist != null &&
          (beforeChecklist == null ||
              !_sameDefinition(currentChecklist, beforeChecklist));

      if (syncedChecklist == null) {
        if (changedLocally) {
          result.add(currentChecklist);
        }
        continue;
      }
      if (currentChecklist == null) {
        result.add(syncedChecklist);
      } else if (changedLocally) {
        result.add(currentChecklist);
      } else {
        result.add(_preserveLocalActivity(syncedChecklist, currentChecklist));
      }
    }

    for (final syncedChecklist in synced) {
      if (!result.any((item) => item.id == syncedChecklist.id) &&
          !currentById.containsKey(syncedChecklist.id)) {
        result.add(syncedChecklist);
      }
    }
    for (final currentChecklist in current) {
      if (!result.any((item) => item.id == currentChecklist.id) &&
          !beforeById.containsKey(currentChecklist.id)) {
        result.add(currentChecklist);
      }
    }
    return result;
  }

  Checklist _preserveLocalActivity(Checklist synced, Checklist local) {
    return synced.copyWith(
      run: ChecklistRun(
        checkedItemIds: _matchCheckedItemsByLabel(
          existingChecklist: local,
          updatedItems: synced.items,
        ),
        updatedAt: local.run.updatedAt,
        completedAt: local.run.completedAt,
      ),
      completionHistory: local.completionHistory,
      reminders: local.reminders,
    );
  }

  bool _sameDefinition(Checklist left, Checklist right) {
    if (left.title != right.title ||
        left.actionLabel != right.actionLabel ||
        left.items.length != right.items.length) {
      return false;
    }
    for (var index = 0; index < left.items.length; index += 1) {
      if (left.items[index].id != right.items[index].id ||
          left.items[index].label != right.items[index].label) {
        return false;
      }
    }
    return true;
  }

  @override
  void dispose() {
    _syncCoordinator?.removeListener(_handleSyncStateChanged);
    super.dispose();
  }

  Future<void> _setOnboardingProgress(OnboardingProgress nextProgress) async {
    _onboardingProgress = nextProgress;
    await _persist(savePreferences: true);
  }

  List<ChecklistItem> _buildItems(List<String> labels) {
    return labels
        .map((label) => label.trim())
        .where((label) => label.isNotEmpty)
        .map((label) => ChecklistItem(id: _newId('item'), label: label))
        .toList();
  }

  ChecklistRun _freshRun() {
    return ChecklistRun(checkedItemIds: <String>{}, updatedAt: DateTime.now());
  }

  Set<String> _matchCheckedItemsByLabel({
    required Checklist existingChecklist,
    required List<ChecklistItem> updatedItems,
  }) {
    final checkedLabelCounts = <String, int>{};

    for (final item in existingChecklist.items) {
      if (!existingChecklist.run.checkedItemIds.contains(item.id)) {
        continue;
      }

      checkedLabelCounts.update(
        item.label,
        (count) => count + 1,
        ifAbsent: () => 1,
      );
    }

    final preservedCheckedIds = <String>{};

    for (final item in updatedItems) {
      final remaining = checkedLabelCounts[item.label] ?? 0;
      if (remaining <= 0) {
        continue;
      }

      preservedCheckedIds.add(item.id);
      checkedLabelCounts[item.label] = remaining - 1;
    }

    return preservedCheckedIds;
  }

  String _newId(String prefix) {
    _idCounter += 1;
    return '$prefix-${DateTime.now().microsecondsSinceEpoch}-$_idCounter';
  }

  Checklist get _starterOnboardingChecklist {
    return starterChecklists().firstWhere(
      (checklist) => checklist.id == _onboardingChecklistId,
    );
  }

  bool _advanceOnboardingAfterToggle({
    required String checklistId,
    required String itemId,
    required Checklist updatedChecklist,
  }) {
    if (!isOnboardingActive || checklistId != _onboardingChecklistId) {
      return false;
    }

    final firstItemId = _firstOnboardingItemId;
    final isChecked = updatedChecklist.run.checkedItemIds.contains(itemId);

    if (onboardingStep == OnboardingStep.checkFirstItem &&
        itemId == firstItemId &&
        isChecked) {
      _onboardingProgress = _onboardingProgress.copyWith(
        step: OnboardingStep.uncheckFirstItem,
      );
      return true;
    }

    if (onboardingStep == OnboardingStep.uncheckFirstItem &&
        itemId == firstItemId &&
        !isChecked) {
      _onboardingProgress = _onboardingProgress.copyWith(
        step: OnboardingStep.finishChecklist,
      );
      return true;
    }

    if (onboardingStep == OnboardingStep.finishChecklist &&
        updatedChecklist.isReady) {
      _onboardingProgress = _onboardingProgress.copyWith(
        step: OnboardingStep.readyState,
      );
      return true;
    }

    return false;
  }

  bool _allowsResetForChecklist(String checklistId) {
    if (!isOnboardingActive) {
      return true;
    }

    return onboardingStep == OnboardingStep.resetChecklist &&
        checklistId == _onboardingChecklistId;
  }

  String? get _firstOnboardingItemId {
    final checklistIndex = _checklists.indexWhere(
      (candidate) => candidate.id == _onboardingChecklistId,
    );
    if (checklistIndex == -1) {
      return null;
    }

    final checklist = _checklists[checklistIndex];
    if (checklist.items.isEmpty) {
      return null;
    }

    return checklist.items.first.id;
  }

  void _replaceChecklist(Checklist updatedChecklist) {
    final index = _checklists.indexWhere(
      (checklist) => checklist.id == updatedChecklist.id,
    );
    _checklists[index] = updatedChecklist;
  }
}
