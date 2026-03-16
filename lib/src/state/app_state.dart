import 'package:flutter/foundation.dart';

import '../data/checklist_repository.dart';
import '../models/checklist.dart';
import '../models/checklist_run.dart';

class AppState extends ChangeNotifier {
  AppState({
    required ChecklistRepository repository,
    required List<Checklist> checklists,
  })  : _repository = repository,
        _checklists = List<Checklist>.from(checklists);

  final ChecklistRepository _repository;
  final List<Checklist> _checklists;

  factory AppState.initialForTesting(List<Checklist> checklists) {
    return AppState(
      repository: ChecklistRepository.inMemory(checklists),
      checklists: checklists,
    );
  }

  List<Checklist> get checklists => List<Checklist>.unmodifiable(_checklists);

  double progressFor(String checklistId) {
    final checklist = _checklistById(checklistId);
    if (checklist.items.isEmpty) {
      return 0;
    }

    return checklist.checkedCount / checklist.items.length;
  }

  String verdictFor(String checklistId) {
    final checklist = _checklistById(checklistId);
    final prefix = checklist.isReady ? 'Ready' : 'Not ready';
    return '$prefix to ${checklist.actionLabel}';
  }

  Future<void> toggleItem(String checklistId, String itemId) async {
    final checklist = _checklistById(checklistId);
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
    await _repository.saveAll(_checklists);
    notifyListeners();
  }

  Checklist _checklistById(String checklistId) {
    return _checklists.firstWhere((checklist) => checklist.id == checklistId);
  }

  void _replaceChecklist(Checklist updatedChecklist) {
    final index =
        _checklists.indexWhere((checklist) => checklist.id == updatedChecklist.id);
    _checklists[index] = updatedChecklist;
  }
}
