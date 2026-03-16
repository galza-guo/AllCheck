import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../app_scope.dart';
import '../l10n.dart';
import '../models/checklist.dart';
import 'edit_screen.dart';

enum _RunMenuAction { edit, startOver, share }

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
                  final result = await Navigator.of(context).push<EditScreenResult>(
                    MaterialPageRoute<EditScreenResult>(
                      builder: (_) => EditScreen(checklistId: checklist.id),
                    ),
                  );
                  if (result == EditScreenResult.deleted && context.mounted) {
                    Navigator.of(context).pop();
                  }
                case _RunMenuAction.startOver:
                  await state.startOver(checklist.id);
                case _RunMenuAction.share:
                  await SharePlus.instance.share(
                    ShareParams(
                      text: _buildShareText(checklist),
                    ),
                  );
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: _RunMenuAction.edit,
                child: Text(context.l10n.edit),
              ),
              PopupMenuItem(
                value: _RunMenuAction.startOver,
                child: Text(context.l10n.startOver),
              ),
              PopupMenuItem(
                value: _RunMenuAction.share,
                child: Text(context.l10n.share),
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
                    _ChecklistItemRow(
                      itemId: item.id,
                      label: item.label,
                      checked: state.isItemChecked(checklistId, item.id),
                      onToggle: () => state.toggleItem(checklistId, item.id),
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
                verdictLabel: checklist.isReady
                    ? context.l10n.readyTo(checklist.actionLabel)
                    : context.l10n.notReadyTo(checklist.actionLabel),
                emphasizedLabel:
                    checklist.isReady ? context.l10n.ready : context.l10n.notReady,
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

String _buildShareText(Checklist checklist) {
  final lines = <String>[
    checklist.title,
    '',
  ];

  for (final item in checklist.items) {
    final checked = checklist.run.checkedItemIds.contains(item.id);
    lines.add('${checked ? '[x]' : '[ ]'} ${item.label}');
  }

  return lines.join('\n');
}

class _ChecklistItemRow extends StatefulWidget {
  const _ChecklistItemRow({
    required this.itemId,
    required this.label,
    required this.checked,
    required this.onToggle,
  });

  final String itemId;
  final String label;
  final bool checked;
  final Future<void> Function() onToggle;

  @override
  State<_ChecklistItemRow> createState() => _ChecklistItemRowState();
}

class _ChecklistItemRowState extends State<_ChecklistItemRow>
    with TickerProviderStateMixin {
  late final AnimationController _pressController;
  late final Animation<double> _scaleAnimation;
  late final AnimationController _strikeController;

  @override
  void initState() {
    super.initState();
    _pressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 180),
    );
    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 1, end: 0.985).chain(
          CurveTween(curve: Curves.easeOut),
        ),
        weight: 40,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.985, end: 1).chain(
          CurveTween(curve: Curves.elasticOut),
        ),
        weight: 60,
      ),
    ]).animate(_pressController);
    _strikeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
      value: widget.checked ? 1 : 0,
    );
  }

  @override
  void didUpdateWidget(covariant _ChecklistItemRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.checked == widget.checked) {
      return;
    }

    _strikeController.animateTo(
      widget.checked ? 1 : 0,
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  void dispose() {
    _pressController.dispose();
    _strikeController.dispose();
    super.dispose();
  }

  Future<void> _handleToggle() async {
    _pressController.forward(from: 0);
    await widget.onToggle();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: ValueKey<String>('checklist-item-row-${widget.itemId}'),
        splashFactory: NoSplash.splashFactory,
        overlayColor: const WidgetStatePropertyAll(Colors.transparent),
        highlightColor: Colors.transparent,
        hoverColor: Colors.transparent,
        onTap: _handleToggle,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
          child: Row(
            children: [
              IgnorePointer(
                child: Checkbox(
                  key: ValueKey<String>('checklist-item-checkbox-${widget.itemId}'),
                  value: widget.checked,
                  onChanged: (_) {},
                  visualDensity: VisualDensity.compact,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  overlayColor:
                      const WidgetStatePropertyAll(Colors.transparent),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AnimatedBuilder(
                  animation: Listenable.merge([
                    _pressController,
                    _strikeController,
                  ]),
                  builder: (context, child) {
                    return Transform.scale(
                      scale: _scaleAnimation.value,
                      alignment: Alignment.centerLeft,
                      child: _AnimatedChecklistLabel(
                        itemId: widget.itemId,
                        label: widget.label,
                        checked: widget.checked,
                        strikeProgress: _strikeController.value,
                        style: theme.textTheme.titleMedium,
                        strikeColor: theme.colorScheme.onSurface,
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AnimatedChecklistLabel extends StatelessWidget {
  const _AnimatedChecklistLabel({
    required this.itemId,
    required this.label,
    required this.checked,
    required this.strikeProgress,
    required this.style,
    required this.strikeColor,
  });

  final String itemId;
  final String label;
  final bool checked;
  final double strikeProgress;
  final TextStyle? style;
  final Color strikeColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textStyle = (style ?? theme.textTheme.bodyLarge!).copyWith(
      color: checked
          ? theme.colorScheme.onSurface.withValues(alpha: 0.6)
          : theme.colorScheme.onSurface,
      fontWeight: FontWeight.w500,
      height: 1.2,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final painter = TextPainter(
          text: TextSpan(text: label, style: textStyle),
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
          maxLines: null,
        )..layout(maxWidth: constraints.maxWidth);

        final lineWidth = painter.width;
        final lineTop = painter.preferredLineHeight * 0.56;

        return Stack(
          children: [
            Text(
              label,
              style: textStyle,
            ),
            Positioned(
              left: 0,
              top: lineTop,
              child: ClipRect(
                child: Align(
                  key: ValueKey<String>('checklist-item-strike-$itemId'),
                  alignment: Alignment.centerLeft,
                  widthFactor: strikeProgress,
                  child: Container(
                    width: lineWidth,
                    height: 1.5,
                    decoration: BoxDecoration(
                      color: strikeColor.withValues(alpha: 0.72),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _BottomLine extends StatelessWidget {
  const _BottomLine({
    required this.verdictLabel,
    required this.emphasizedLabel,
    required this.progress,
    required this.progressColor,
    required this.backgroundColor,
    required this.textStyle,
  });

  final String verdictLabel;
  final String emphasizedLabel;
  final double progress;
  final Color progressColor;
  final Color backgroundColor;
  final TextStyle? textStyle;

  @override
  Widget build(BuildContext context) {
    final baseStyle = textStyle ?? Theme.of(context).textTheme.titleLarge!;
    final trailingText = verdictLabel.replaceFirst(emphasizedLabel, '');
    final verdictSpan = TextSpan(
      style: baseStyle,
      children: [
        TextSpan(
          text: emphasizedLabel,
          style: baseStyle.copyWith(fontStyle: FontStyle.italic),
        ),
        TextSpan(
          text: trailingText,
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
