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
       _library = List<Checklist>.from(checklists),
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
  final List<Checklist> _library;
  List<Checklist>? _practice;
  List<Checklist> get _checklists => _practice ?? _library;
  List<Checklist> get deviceLibrary => List.unmodifiable(_library);
  bool get isPracticing => _practice != null;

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
    final freshInstall = !resolvedRepository.initialized;
    final initialChecklists = freshInstall
        ? starterChecklists(
                resolveAppLocalizations(
                  preferences.locale ?? PlatformDispatcher.instance.locale,
                ),
              )
              .map(
                (sample) => sample.copyWith(
                  run: ChecklistRun(
                    checkedItemIds: {},
                    updatedAt: DateTime.now(),
                  ),
                ),
              )
              .toList()
        : storedChecklists;
    // The optional demonstration never resumes on top of a real library.
    const normalizedOnboardingProgress = OnboardingProgress.completed;
    if (freshInstall) {
      await resolvedRepository.saveAll(initialChecklists);
    }

    if (!onboardingProgress.hasSeenOnboarding) {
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
      freshInstall: freshInstall,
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
    if (checklist.runItems.isEmpty) {
      return 0;
    }

    return checklist.checkedCount / checklist.runItems.length;
  }

  String progressLabelFor(String checklistId, AppLocalizations l10n) {
    final checklist = checklistById(checklistId);
    return l10n.progressLabel(
      checklist.checkedCount,
      checklist.runItems.length,
    );
  }

  String verdictFor(String checklistId, AppLocalizations l10n) {
    final checklist = checklistById(checklistId);
    if (checklist.runAction.isEmpty) {
      return checklist.isReady ? l10n.ready : l10n.notReady;
    }
    return checklist.isReady
        ? l10n.readyTo(checklist.runAction)
        : l10n.notReadyTo(checklist.runAction);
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
    String? runId,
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
    if (runId != null && runId != checklist.run.id) return false;
    if (!checklist.runItems.any((item) => item.id == itemId)) {
      return false;
    }

    final now = changedAt ?? DateTime.now();
    final run = checklist.run;
    final last = run.changedAt[itemId] ?? run.boundary;
    final wasChecked = run.checkedItemIds.contains(itemId);
    if (rejectStaleChange &&
        (now.isBefore(last) ||
            (now.isAtSameMomentAs(last) &&
                isChecked &&
                !wasChecked &&
                run.changedAt.containsKey(itemId)))) {
      return false;
    }
    if (wasChecked == isChecked) {
      // A newer confirmation of the same value also supersedes older taps.
      if (rejectStaleChange && now.isAfter(last)) {
        _replaceChecklist(
          checklist.copyWith(
            run: run.copyWith(
              changedAt: {...run.changedAt, itemId: now},
              updatedAt: now.isAfter(run.updatedAt) ? now : run.updatedAt,
            ),
          ),
        );
        await _persist(saveChecklists: true, syncDefinitions: false);
      }
      return true;
    }
    final checked = {...run.checkedItemIds};
    if (isChecked) {
      checked.add(itemId);
    } else {
      checked.remove(itemId);
    }
    final updatedChecklist = checklist.applyRun(
      checklist
          .snapshot(now)
          .copyWith(
            checkedItemIds: checked,
            updatedAt: now.isAfter(run.updatedAt) ? now : run.updatedAt,
            changedAt: {...run.changedAt, itemId: now},
          ),
      practice: isOnboardingActive,
    );
    _replaceChecklist(updatedChecklist);
    final didAdvanceOnboarding = _advanceOnboardingAfterToggle(
      checklistId: checklistId,
      itemId: itemId,
      updatedChecklist: updatedChecklist,
    );
    await _persist(
      saveChecklists: !isOnboardingActive,
      savePreferences: didAdvanceOnboarding,
      syncDefinitions: false,
    );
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

    await _persist(
      saveChecklists: !isOnboardingActive,
      savePreferences: didAdvanceOnboarding,
      syncDefinitions: false,
    );
  }

  Future<void> openForUse(String id) async {
    if (!isOnboardingActive && checklistById(id).isReady) await startOver(id);
  }

  Future<void> undoRestart(
    String id,
    ChecklistRun previous,
    String replacementId,
  ) async {
    final current = _library.where((c) => c.id == id).firstOrNull;
    if (current == null ||
        current.run.id != replacementId ||
        current.run.started ||
        isOnboardingActive) {
      return;
    }
    final now = DateTime.now();
    _replaceChecklist(
      current.copyWith(
        run: previous.copyWith(
          id: _newId('run'),
          updatedAt: now,
          boundary: now,
          changedAt: {},
        ),
      ),
    );
    await _persist(saveChecklists: true, syncDefinitions: false);
  }

  Future<bool> resetChecklistFromWatch(
    String checklistId, {
    DateTime? changedAt,
    String? runId,
    String? nextRunId,
  }) async {
    if (isOnboardingActive) return false;
    final checklist = _library.where((c) => c.id == checklistId).firstOrNull;
    if (checklist == null) return false;
    if (nextRunId != null && checklist.run.id == nextRunId) return true;
    if (runId != null && checklist.run.id != runId) return false;
    final when = changedAt ?? DateTime.now();
    if (when.isBefore(checklist.run.updatedAt)) return false;
    _replaceChecklist(
      checklist.copyWith(
        run: ChecklistRun(
          id: nextRunId ?? _newId('run'),
          checkedItemIds: {},
          updatedAt: when,
        ),
      ),
    );
    await _persist(saveChecklists: true, syncDefinitions: false);
    return true;
  }

  /// Inline changes apply to this occasion. Only explicit "Every time"
  /// changes are also written to the reusable definition.
  Future<bool> saveRunItem(
    String id, {
    required String runId,
    required String label,
    required bool keep,
    String? itemId,
    bool remove = false,
  }) async {
    final c = _checklists.where((c) => c.id == id).firstOrNull;
    if (c == null || c.run.id != runId || isOnboardingActive) return false;
    final text = label.trim();
    final key = itemId ?? _newId('item');
    final now = DateTime.now();
    final run = c.snapshot(now);
    if (itemId != null && !run.addedIds.contains(key)) return false;
    if (!remove &&
        (text.isEmpty ||
            c.runItems.any((i) => i.id != key && i.label == text))) {
      return false;
    }
    final existing = c.runItems.where((i) => i.id == key).firstOrNull;
    final wasPermanent = existing != null && !run.temporaryIds.contains(key);
    final permanent = keep && !remove;
    final definitionChanged = wasPermanent || permanent;
    if (permanent && c.items.any((i) => i.id != key && i.label == text)) {
      return false;
    }
    if (wasPermanent &&
        !c.items.any((i) => i.id == key && i.label == existing.label)) {
      return false;
    }
    final item = ChecklistItem(id: key, label: text);
    List<ChecklistItem> replace(List<ChecklistItem> source, bool include) => [
      for (final old in source)
        if (old.id != key) old else if (include) item,
      if (include && !source.any((i) => i.id == key)) item,
    ];
    final items = replace(c.runItems, !remove);
    final definition = replace(c.items, permanent);
    if (items.isEmpty || definition.isEmpty) return false;
    final checked = {...run.checkedItemIds};
    if (remove || existing?.label != text) checked.remove(key);
    final temporary = {...run.temporaryIds}..remove(key);
    final added = {...run.addedIds}..remove(key);
    if (!remove) {
      added.add(key);
      if (!keep) temporary.add(key);
    }
    final updated = c.applyRun(
      run.copyWith(
        items: items,
        checkedItemIds: checked,
        updatedAt: now,
        addedIds: added,
        temporaryIds: temporary,
        changedAt: {...run.changedAt, key: now},
      ),
    );
    _replaceChecklist(updated.copyWith(items: definition));
    await _persist(saveChecklists: true, syncDefinitions: definitionChanged);
    return true;
  }

  Future<bool> addToFutureChecks(String id, String label) async {
    final c = _library.where((c) => c.id == id).firstOrNull;
    final text = label.trim();
    if (c == null ||
        isOnboardingActive ||
        text.isEmpty ||
        c.items.any((i) => i.label == text)) {
      return false;
    }
    _replaceChecklist(
      c.withDefinition(
        title: c.title,
        actionLabel: c.actionLabel,
        items: [
          ...c.items,
          ChecklistItem(id: _newId('item'), label: text),
        ],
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

    _practice = null;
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
    _practice = starterChecklists(
      resolveAppLocalizations(locale ?? PlatformDispatcher.instance.locale),
    );
    await _setOnboardingProgress(OnboardingProgress.firstLaunch);
  }

  Future<void> dismissPractice() async {
    _practice = null;
    await _setOnboardingProgress(OnboardingProgress.completed);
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
    List<String>? itemIds,
  }) async {
    final checklist = checklistById(checklistId);
    final oldIds = checklist.items.map((i) => i.id).toSet();
    final updatedItems = <ChecklistItem>[];
    for (final (index, label) in itemLabels.indexed) {
      if (label.trim().isEmpty) continue;
      final id = itemIds == null
          ? checklist.items
                .where(
                  (item) =>
                      item.label == label.trim() && oldIds.contains(item.id),
                )
                .firstOrNull
                ?.id
          : itemIds[index];
      updatedItems.add(
        ChecklistItem(
          id: id != null && oldIds.remove(id) ? id : _newId('item'),
          label: label.trim(),
        ),
      );
    }
    _replaceChecklist(
      checklist.withDefinition(
        title: title.trim(),
        actionLabel: actionLabel.trim(),
        items: updatedItems,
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
    await _persist(saveChecklists: true, syncDefinitions: false);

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
    bool syncDefinitions = true,
  }) async {
    if (saveChecklists) {
      await _repository.saveAll(_library);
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
    if (saveChecklists && syncDefinitions) {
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
        final beforeSync = List<Checklist>.from(_library);
        final merged = await coordinator.synchronize(
          beforeSync,
          freshInstall: _needsInitialCloudMerge,
        );
        if (coordinator.state == ChecklistSyncState.synced) {
          _needsInitialCloudMerge = false;
          final reconciled = _reconcileSyncResult(
            beforeSync: beforeSync,
            synced: merged,
            current: _library,
          );
          _library
            ..clear()
            ..addAll(reconciled);
          await _repository.saveAll(_library);
          for (final before in beforeSync.where(
            (c) => c.reminders.isNotEmpty,
          )) {
            final after = reconciled
                .where((c) => c.id == before.id)
                .firstOrNull;
            try {
              if (after == null) {
                await _reminderScheduler.cancel(before);
              } else if (after.title != before.title) {
                await _reminderScheduler.replace(
                  before,
                  after,
                  requestPermission: false,
                );
              }
            } catch (_) {
              // A notification failure must not roll back a library refresh.
            }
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
          !beforeById.containsKey(syncedChecklist.id) &&
          !currentById.containsKey(syncedChecklist.id)) {
        result.add(syncedChecklist);
      }
    }
    for (final currentChecklist in current) {
      if (!result.any((item) => item.id == currentChecklist.id) &&
          (!beforeById.containsKey(currentChecklist.id) ||
              !_sameDefinition(
                currentChecklist,
                beforeById[currentChecklist.id]!,
              ) ||
              currentChecklist.run != beforeById[currentChecklist.id]!.run)) {
        result.add(currentChecklist);
      }
    }
    return result;
  }

  Checklist _preserveLocalActivity(Checklist synced, Checklist local) =>
      local.withDefinition(
        title: synced.title,
        actionLabel: synced.actionLabel,
        items: synced.items,
      );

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
    return ChecklistRun(
      id: _newId('run'),
      checkedItemIds: <String>{},
      updatedAt: DateTime.now(),
    );
  }

  String _newId(String prefix) {
    _idCounter += 1;
    return '$prefix-${DateTime.now().microsecondsSinceEpoch}-$_idCounter';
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
