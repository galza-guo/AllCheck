import 'package:flutter/foundation.dart';

import '../data/app_preferences_repository.dart';
import '../data/checklist_repository.dart';
import '../data/starter_checklists.dart';
import '../models/checklist.dart';
import '../models/checklist_item.dart';
import '../models/checklist_run.dart';
import '../models/onboarding_progress.dart';

class AppState extends ChangeNotifier {
  AppState({
    required ChecklistRepository repository,
    required AppPreferencesRepository preferencesRepository,
    required List<Checklist> checklists,
    required OnboardingProgress onboardingProgress,
  }) : _repository = repository,
       _preferencesRepository = preferencesRepository,
       _checklists = List<Checklist>.from(checklists),
       _onboardingProgress = _normalizedOnboardingProgress(
         checklists: checklists,
         onboardingProgress: onboardingProgress,
       );

  final ChecklistRepository _repository;
  final AppPreferencesRepository _preferencesRepository;
  final List<Checklist> _checklists;
  OnboardingProgress _onboardingProgress;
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
  }) async {
    final resolvedRepository = repository ?? await ChecklistRepository.create();
    final resolvedPreferencesRepository =
        preferencesRepository ?? await AppPreferencesRepository.create();
    final storedChecklists = await resolvedRepository.loadAll();
    final onboardingProgress = await resolvedPreferencesRepository
        .loadOnboardingProgress();
    final initialChecklists = storedChecklists.isEmpty
        ? starterChecklists()
        : storedChecklists;
    final normalizedOnboardingProgress = _normalizedOnboardingProgress(
      checklists: initialChecklists,
      onboardingProgress: onboardingProgress,
    );

    if (storedChecklists.isEmpty) {
      await resolvedRepository.saveAll(initialChecklists);
    }

    if (normalizedOnboardingProgress != onboardingProgress) {
      await resolvedPreferencesRepository.saveOnboardingProgress(
        normalizedOnboardingProgress,
      );
    }

    return AppState(
      repository: resolvedRepository,
      preferencesRepository: resolvedPreferencesRepository,
      checklists: initialChecklists,
      onboardingProgress: normalizedOnboardingProgress,
    );
  }

  factory AppState.initialForTesting(
    List<Checklist> checklists, {
    AppPreferencesRepository? preferencesRepository,
    OnboardingProgress onboardingProgress = OnboardingProgress.completed,
  }) {
    final normalizedOnboardingProgress = _normalizedOnboardingProgress(
      checklists: checklists,
      onboardingProgress: onboardingProgress,
    );
    return AppState(
      repository: ChecklistRepository.inMemory(checklists),
      preferencesRepository:
          preferencesRepository ??
          AppPreferencesRepository.inMemory(normalizedOnboardingProgress),
      checklists: checklists,
      onboardingProgress: normalizedOnboardingProgress,
    );
  }

  List<Checklist> get checklists => List<Checklist>.unmodifiable(_checklists);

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

  String progressLabelFor(String checklistId) {
    final checklist = checklistById(checklistId);
    return '${checklist.checkedCount} of ${checklist.items.length} checked';
  }

  String verdictFor(String checklistId) {
    final checklist = checklistById(checklistId);
    final prefix = checklist.isReady ? 'Ready' : 'Not ready';
    return '$prefix to ${checklist.actionLabel}';
  }

  String stateLabelFor(String checklistId) {
    final checklist = checklistById(checklistId);
    if (checklist.isReady) {
      return 'Ready';
    }

    if (checklist.checkedCount == 0) {
      return 'Untouched';
    }

    return 'In progress';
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
    if (!onboardingAllowsItemTap(checklistId, itemId)) {
      return;
    }

    final checklist = checklistById(checklistId);
    final nextCheckedIds = Set<String>.from(checklist.run.checkedItemIds);

    if (nextCheckedIds.contains(itemId)) {
      nextCheckedIds.remove(itemId);
    } else {
      nextCheckedIds.add(itemId);
    }

    final updatedChecklist = checklist.copyWith(
      run: ChecklistRun(
        checkedItemIds: nextCheckedIds,
        updatedAt: DateTime.now(),
      ),
    );
    _replaceChecklist(updatedChecklist);
    final didAdvanceOnboarding = _advanceOnboardingAfterToggle(
      checklistId: checklistId,
      itemId: itemId,
      updatedChecklist: updatedChecklist,
    );
    await _persist(saveChecklists: true, saveOnboarding: didAdvanceOnboarding);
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

    await _persist(saveChecklists: true, saveOnboarding: didAdvanceOnboarding);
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

  Future<void> createChecklist({
    required String title,
    required String actionLabel,
    required List<String> itemLabels,
  }) async {
    _checklists.add(
      Checklist(
        id: _newId('checklist'),
        title: title.trim(),
        actionLabel: actionLabel.trim(),
        items: _buildItems(itemLabels),
        run: _freshRun(),
      ),
    );
    await _persist(saveChecklists: true);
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
        ),
      ),
    );
    await _persist(saveChecklists: true);
  }

  Future<Checklist> duplicateChecklist(String checklistId) async {
    final checklist = checklistById(checklistId);
    final sourceIndex = _checklists.indexWhere(
      (candidate) => candidate.id == checklistId,
    );
    final duplicate = Checklist(
      id: _newId('checklist'),
      title: '${checklist.title} Copy',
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
    _checklists.removeWhere((checklist) => checklist.id == checklistId);
    await _persist(saveChecklists: true);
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
    bool saveOnboarding = false,
  }) async {
    if (saveChecklists) {
      await _repository.saveAll(_checklists);
    }

    if (saveOnboarding) {
      await _preferencesRepository.saveOnboardingProgress(_onboardingProgress);
    }

    notifyListeners();
  }

  Future<void> _setOnboardingProgress(OnboardingProgress nextProgress) async {
    _onboardingProgress = nextProgress;
    await _persist(saveOnboarding: true);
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
