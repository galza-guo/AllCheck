import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../models/checklist.dart';
import '../state/app_state.dart';
import 'edit_screen.dart';
import 'run_screen.dart';

enum _ChecklistMenuAction { edit, duplicate, delete }

class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final checklists = state.checklists;

    return Scaffold(
      appBar: AppBar(
        title: const Text('CheckList'),
      ),
      body: SafeArea(
        child: checklists.isEmpty
            ? const _EmptyLibrary()
            : ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 112),
                itemCount: checklists.length,
                separatorBuilder: (_, _) => const SizedBox(height: 14),
                itemBuilder: (context, index) {
                  final checklist = checklists[index];
                  return _ChecklistCard(
                    checklist: checklist,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => RunScreen(checklistId: checklist.id),
                        ),
                      );
                    },
                    onActionSelected: (action) {
                      _handleAction(context, state, checklist, action);
                    },
                  );
                },
              ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const EditScreen(),
            ),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('New checklist'),
      ),
    );
  }

  Future<void> _handleAction(
    BuildContext context,
    AppState state,
    Checklist checklist,
    _ChecklistMenuAction action,
  ) async {
    switch (action) {
      case _ChecklistMenuAction.edit:
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => EditScreen(checklistId: checklist.id),
          ),
        );
      case _ChecklistMenuAction.duplicate:
        await state.duplicateChecklist(checklist.id);
      case _ChecklistMenuAction.delete:
        await state.deleteChecklist(checklist.id);
    }
  }
}

class _ChecklistCard extends StatelessWidget {
  const _ChecklistCard({
    required this.checklist,
    required this.onTap,
    required this.onActionSelected,
  });

  final Checklist checklist;
  final VoidCallback onTap;
  final ValueChanged<_ChecklistMenuAction> onActionSelected;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    final progress = state.progressFor(checklist.id);
    final progressColor =
        checklist.isReady ? theme.colorScheme.tertiary : theme.colorScheme.primary;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            checklist.title,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            state.stateLabelFor(checklist.id),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.secondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    PopupMenuButton<_ChecklistMenuAction>(
                      onSelected: onActionSelected,
                      itemBuilder: (context) => const [
                        PopupMenuItem(
                          value: _ChecklistMenuAction.edit,
                          child: Text('Edit'),
                        ),
                        PopupMenuItem(
                          value: _ChecklistMenuAction.duplicate,
                          child: Text('Duplicate'),
                        ),
                        PopupMenuItem(
                          value: _ChecklistMenuAction.delete,
                          child: Text('Delete'),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 8,
                    valueColor: AlwaysStoppedAnimation<Color>(progressColor),
                    backgroundColor: theme.colorScheme.surfaceContainerHighest,
                  ),
                ),
                const SizedBox(height: 12),
                Text(state.progressLabelFor(checklist.id)),
                const SizedBox(height: 4),
                Text(
                  state.verdictFor(checklist.id),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyLibrary extends StatelessWidget {
  const _EmptyLibrary();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.checklist_rounded,
              size: 56,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              'Create your first checklist',
              style: theme.textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Build a repeatable routine, run it, and leave with confidence.',
              style: theme.textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
