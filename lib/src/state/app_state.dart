import 'package:flutter/foundation.dart';

import '../data/checklist_repository.dart';
import '../data/starter_checklists.dart';
import '../models/checklist.dart';
import '../models/checklist_item.dart';
import '../models/checklist_run.dart';

class AppState extends ChangeNotifier {
  AppState({
    required ChecklistRepository repository,
    required List<Checklist> checklists,
  })  : _repository = repository,
        _checklists = List<Checklist>.from(checklists);

  final ChecklistRepository _repository;
  final List<Checklist> _checklists;
  int _idCounter = 0;

  static Future<AppState> bootstrap({
    ChecklistRepository? repository,
  }) async {
    final resolvedRepository = repository ?? await ChecklistRepository.create();
    final storedChecklists = await resolvedRepository.loadAll();
    final initialChecklists =
        storedChecklists.isEmpty ? starterChecklists() : storedChecklists;

    if (storedChecklists.isEmpty) {
      await resolvedRepository.saveAll(initialChecklists);
    }

    return AppState(
      repository: resolvedRepository,
      checklists: initialChecklists,
    );
  }

  factory AppState.initialForTesting(List<Checklist> checklists) {
    return AppState(
      repository: ChecklistRepository.inMemory(checklists),
      checklists: checklists,
    );
  }

  List<Checklist> get checklists => List<Checklist>.unmodifiable(_checklists);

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

  Future<void> toggleItem(String checklistId, String itemId) async {
    final checklist = checklistById(checklistId);
    final nextCheckedIds = Set<String>.from(checklist.run.checkedItemIds);

    if (nextCheckedIds.contains(itemId)) {
      nextCheckedIds.remove(itemId);
    } else {
      nextCheckedIds.add(itemId);
    }

    _replaceChecklist(
      checklist.copyWith(
        run: ChecklistRun(
          checkedItemIds: nextCheckedIds,
          updatedAt: DateTime.now(),
        ),
      ),
    );
    await _persist();
  }

  Future<void> startOver(String checklistId) async {
    final checklist = checklistById(checklistId);
    _replaceChecklist(
      checklist.copyWith(
        run: _freshRun(),
      ),
    );
    await _persist();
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
    await _persist();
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
    await _persist();
  }

  Future<Checklist> duplicateChecklist(String checklistId) async {
    final checklist = checklistById(checklistId);
    final sourceIndex =
        _checklists.indexWhere((candidate) => candidate.id == checklistId);
    final duplicate = Checklist(
      id: _newId('checklist'),
      title: '${checklist.title} Copy',
      actionLabel: checklist.actionLabel,
      items: [
        for (final item in checklist.items)
          ChecklistItem(
            id: _newId('item'),
            label: item.label,
          ),
      ],
      run: _freshRun(),
    );
    _checklists.insert(sourceIndex + 1, duplicate);
    await _persist();
    return duplicate;
  }

  Future<void> deleteChecklist(String checklistId) async {
    _checklists.removeWhere((checklist) => checklist.id == checklistId);
    await _persist();
  }

  Future<void> reorderChecklists(int oldIndex, int newIndex) async {
    if (newIndex > oldIndex) {
      newIndex -= 1;
    }

    final checklist = _checklists.removeAt(oldIndex);
    _checklists.insert(newIndex, checklist);
    await _persist();
  }

  Future<void> _persist() async {
    await _repository.saveAll(_checklists);
    notifyListeners();
  }

  List<ChecklistItem> _buildItems(List<String> labels) {
    return labels
        .map((label) => label.trim())
        .where((label) => label.isNotEmpty)
        .map(
          (label) => ChecklistItem(
            id: _newId('item'),
            label: label,
          ),
        )
        .toList();
  }

  ChecklistRun _freshRun() {
    return ChecklistRun(
      checkedItemIds: <String>{},
      updatedAt: DateTime.now(),
    );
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

  void _replaceChecklist(Checklist updatedChecklist) {
    final index =
        _checklists.indexWhere((checklist) => checklist.id == updatedChecklist.id);
    _checklists[index] = updatedChecklist;
  }
}
