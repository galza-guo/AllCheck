import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app_scope.dart';
import 'edit_screen.dart';

enum _RunMenuAction { edit, duplicate, startOver, delete }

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
                case _RunMenuAction.startOver:
                  await state.startOver(checklist.id);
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
                value: _RunMenuAction.startOver,
                child: Text('Start over'),
              ),
              PopupMenuItem(
                value: _RunMenuAction.delete,
                child: Text('Delete'),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SafeArea(
              bottom: false,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                children: [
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
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
              child: _BottomLine(
                actionLabel: checklist.actionLabel,
                isReady: checklist.isReady,
                progress: progress,
                progressColor: progressColor,
                backgroundColor: theme.colorScheme.surfaceContainerHighest,
                textStyle: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomLine extends StatelessWidget {
  const _BottomLine({
    required this.actionLabel,
    required this.isReady,
    required this.progress,
    required this.progressColor,
    required this.backgroundColor,
    required this.textStyle,
  });

  final String actionLabel;
  final bool isReady;
  final double progress;
  final Color progressColor;
  final Color backgroundColor;
  final TextStyle? textStyle;

  @override
  Widget build(BuildContext context) {
    final baseStyle = textStyle ?? Theme.of(context).textTheme.titleLarge!;
    final verdictSpan = TextSpan(
      style: baseStyle,
      children: [
        TextSpan(
          text: isReady ? 'Ready' : 'Not ready',
          style: baseStyle.copyWith(fontStyle: FontStyle.italic),
        ),
        TextSpan(
          text: ' to $actionLabel',
        ),
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = math.min(constraints.maxWidth, 340.0);
        final painter = TextPainter(
          text: verdictSpan,
          textAlign: TextAlign.center,
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
          maxLines: 2,
        )..layout(maxWidth: maxWidth);
        final verdictWidth = painter.width.clamp(140.0, maxWidth);

        return Center(
          child: SizedBox(
            width: verdictWidth,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text.rich(
                  verdictSpan,
                  key: const ValueKey<String>('run-verdict'),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: SizedBox(
                    height: 8,
                    child: LinearProgressIndicator(
                      value: progress,
                      valueColor:
                          AlwaysStoppedAnimation<Color>(progressColor),
                      backgroundColor: backgroundColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
