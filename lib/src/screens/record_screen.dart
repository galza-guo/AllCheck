import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../l10n.dart';
import '../models/checklist_run.dart';
import '../theme/app_layout.dart';
import '../widgets/app_page.dart';
import 'run_item_sheet.dart';

class RecordScreen extends StatelessWidget {
  const RecordScreen({
    super.key,
    required this.checklistId,
    required this.record,
  });
  final String checklistId;
  final CompletionRecord record;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final state = AppScope.of(context);
    final checklist = state.checklists
        .where((c) => c.id == checklistId)
        .firstOrNull;
    final theme = Theme.of(context);
    final date = record.time.toLocal();
    final local = MaterialLocalizations.of(context);
    final canRestart = checklist != null && checklist.currentRecord == record;
    return Scaffold(
      appBar: AllCheckAppBar(
        title: Text(record.title ?? checklist?.title ?? l.completionHistory),
      ),
      body: SafeArea(
        child: AppContentFrame(
          child: ListView(
            padding: const EdgeInsets.all(AppLayout.gutter),
            children: [
              Text(
                '${local.formatFullDate(date)} · ${local.formatTimeOfDay(TimeOfDay.fromDateTime(date), alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context))}',
                style: theme.textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppLayout.space20),
              if (record.items.isEmpty)
                Center(child: Text(l.dateOnly))
              else
                AppSurfaceCard(
                  child: Column(
                    children: [
                      for (final item in record.items) ...[
                        if (item != record.items.first)
                          const Divider(height: AppLayout.space32),
                        Row(
                          children: [
                            Icon(
                              Icons.check_rounded,
                              color: theme.colorScheme.tertiary,
                            ),
                            const SizedBox(width: AppLayout.space12),
                            Expanded(
                              child: Text(
                                item.label,
                                style: theme.textTheme.bodyLarge,
                              ),
                            ),
                            if (record.temporaryIds.contains(item.id)) ...[
                              const SizedBox(width: AppLayout.space8),
                              Text(
                                l.thisTime,
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              if (checklist != null) ...[
                const SizedBox(height: AppLayout.space12),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton.icon(
                    onPressed: () async {
                      final saved = await showRunItemSheet(
                        context,
                        checklist,
                        futureOnly: true,
                      );
                      if (saved == true && context.mounted) {
                        ScaffoldMessenger.of(
                          context,
                        ).showSnackBar(SnackBar(content: Text(l.futureSaved)));
                      }
                    },
                    icon: const Icon(Icons.add),
                    label: Text(l.addFuture),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      bottomNavigationBar: canRestart
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(AppLayout.gutter),
                child: Center(
                  heightFactor: 1,
                  child: FilledButton(
                    onPressed: () async {
                      final current = state.checklists
                          .where((c) => c.id == checklistId)
                          .firstOrNull;
                      if (current == null ||
                          !current.isReady ||
                          current.run.id != checklist.run.id) {
                        return;
                      }
                      await state.startOver(checklistId);
                      if (context.mounted) Navigator.pop(context);
                    },
                    child: Text(l.checkAgain),
                  ),
                ),
              ),
            )
          : null,
    );
  }
}
