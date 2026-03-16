import 'package:flutter/material.dart';

import '../app_scope.dart';
import 'edit_screen.dart';

enum _RunMenuAction { edit, duplicate, delete }

class RunScreen extends StatelessWidget {
  const RunScreen({
    super.key,
    required this.checklistId,
  });

  final String checklistId;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final checklist = state.checklistById(checklistId);
    final theme = Theme.of(context);
    final progress = state.progressFor(checklistId);
    final progressColor =
        checklist.isReady ? theme.colorScheme.tertiary : theme.colorScheme.primary;

    return Scaffold(
      appBar: AppBar(
        title: Text(checklist.title),
        actions: [
          PopupMenuButton<_RunMenuAction>(
            icon: const Icon(Icons.more_horiz),
            onSelected: (action) async {
              switch (action) {
                case _RunMenuAction.edit:
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => EditScreen(checklistId: checklist.id),
                    ),
                  );
                case _RunMenuAction.duplicate:
                  await state.duplicateChecklist(checklist.id);
                  if (!context.mounted) {
                    return;
                  }
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Checklist duplicated'),
                    ),
                  );
                case _RunMenuAction.delete:
                  await state.deleteChecklist(checklist.id);
                  if (!context.mounted) {
                    return;
                  }
                  Navigator.of(context).pop();
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: _RunMenuAction.edit,
                child: Text('Edit'),
              ),
              PopupMenuItem(
                value: _RunMenuAction.duplicate,
                child: Text('Duplicate'),
              ),
              PopupMenuItem(
                value: _RunMenuAction.delete,
                child: Text('Delete'),
              ),
            ],
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 10,
                        valueColor:
                            AlwaysStoppedAnimation<Color>(progressColor),
                        backgroundColor:
                            theme.colorScheme.surfaceContainerHighest,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      state.progressLabelFor(checklistId),
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      state.verdictFor(checklistId),
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      checklist.isReady
                          ? 'All set. You can move on or start over for a fresh pass.'
                          : 'Finish every item to turn this routine green.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.secondary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (checklist.isReady)
                      FilledButton.icon(
                        onPressed: () => Navigator.of(context).maybePop(),
                        icon: const Icon(Icons.check_circle_outline),
                        label: const Text('Done for now'),
                      ),
                    if (checklist.isReady) const SizedBox(height: 8),
                    TextButton.icon(
                      onPressed: () => state.startOver(checklistId),
                      icon: const Icon(Icons.restart_alt),
                      label: const Text('Start over'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            for (final item in checklist.items) ...[
              Card(
                child: CheckboxListTile(
                  value: state.isItemChecked(checklistId, item.id),
                  onChanged: (_) => state.toggleItem(checklistId, item.id),
                  title: Text(item.label),
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
          ],
        ),
      ),
    );
  }
}
