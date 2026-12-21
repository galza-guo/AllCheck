import 'dart:async';
import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../l10n.dart';
import '../models/onboarding_progress.dart';
import '../onboarding/onboarding_keys.dart';
import '../shake_reset_controller.dart';
import '../theme/app_layout.dart';
import '../widgets/app_page.dart';
import '../models/checklist_run.dart';
import '../widgets/check_time.dart';
import 'edit_screen.dart';
import 'record_screen.dart';
import 'run_item_sheet.dart';

class RunScreen extends StatefulWidget {
  const RunScreen({
    super.key,
    required this.checklistId,
    this.hiddenResetMode = HiddenResetMode.auto,
    this.shakeResetEvents,
  });

  final String checklistId;
  final HiddenResetMode hiddenResetMode;
  final Stream<void>? shakeResetEvents;

  @override
  State<RunScreen> createState() => _RunScreenState();
}

class _RunScreenState extends State<RunScreen>
    with SingleTickerProviderStateMixin {
  static const _startOverDuration = Duration(milliseconds: 620);

  late final AnimationController _startOverController;
  late final Animation<double> _startOverTurns;
  StreamSubscription<void>? _shakeSubscription;
  bool _isHandlingStartOver = false;
  bool _isStartOverPromptOpen = false;
  bool _shakeUnavailable = false;

  @override
  void initState() {
    super.initState();
    _startOverController = AnimationController(
      vsync: this,
      duration: _startOverDuration,
    );
    _startOverTurns = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 0,
          end: 0.88,
        ).chain(CurveTween(curve: Curves.easeOutCubic)),
        weight: 72,
      ),
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 0.88,
          end: 1.0,
        ).chain(CurveTween(curve: Curves.elasticOut)),
        weight: 28,
      ),
    ]).animate(_startOverController);
    _bindShakeDetectionIfNeeded();
  }

  @override
  void dispose() {
    _shakeSubscription?.cancel();
    _startOverController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant RunScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.hiddenResetMode == widget.hiddenResetMode &&
        oldWidget.shakeResetEvents == widget.shakeResetEvents) {
      return;
    }

    _shakeUnavailable = false;
    _shakeSubscription?.cancel();
    _bindShakeDetectionIfNeeded();
  }

  bool get _prefersShakeReset {
    return switch (widget.hiddenResetMode) {
      HiddenResetMode.shake => true,
      HiddenResetMode.longPress => false,
      HiddenResetMode.auto => platformSupportsShakeDetection(),
    };
  }

  bool get _usesLongPressReset {
    return widget.hiddenResetMode == HiddenResetMode.longPress ||
        (!_prefersShakeReset) ||
        _shakeUnavailable;
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final checklist = state.checklists
        .where((c) => c.id == widget.checklistId)
        .firstOrNull;
    if (checklist == null) {
      return Scaffold(
        appBar: const AllCheckAppBar(),
        body: Center(child: Text(context.l10n.listChanged)),
      );
    }
    final theme = Theme.of(context);
    final isOnboardingActive = state.isOnboardingActive;
    final progress = state.progressFor(widget.checklistId);
    final started = checklist.run.started;
    final l = context.l10n;
    final items = checklist.runItems;
    final record = isOnboardingActive ? null : checklist.currentRecord;
    final remaining = checklist.remaining;
    final firstMissing = items
        .where((i) => !checklist.run.checkedItemIds.contains(i.id))
        .firstOrNull;
    final summary = remaining == 1
        ? '${l.leftToCheck(1)} · ${firstMissing!.label}'
        : l.leftToCheck(remaining);
    final showRemaining = !isOnboardingActive && !checklist.isReady && started;
    final timestamp = checklist.isReady
        ? checklist.run.completedAt
        : checklist.run.startedAt;
    final progressColor = checklist.isReady
        ? theme.colorScheme.tertiary
        : theme.colorScheme.primary;

    return Scaffold(
      appBar: AllCheckAppBar(
        title: Text(checklist.runTitle),
        actions: isOnboardingActive
            ? null
            : [
                IconButton(
                  key: const ValueKey<String>('completion-history-button'),
                  icon: const Icon(Icons.history_rounded),
                  tooltip: context.l10n.completionHistory,
                  onPressed: () => _showCompletionHistory(checklist.records),
                ),
                IconButton(
                  icon: const Icon(Icons.edit_outlined),
                  tooltip: context.l10n.edit,
                  onPressed: () async {
                    final result = await Navigator.of(context)
                        .push<EditScreenResult>(
                          MaterialPageRoute<EditScreenResult>(
                            builder: (_) =>
                                EditScreen(checklistId: checklist.id),
                          ),
                        );
                    if (result == EditScreenResult.deleted && context.mounted) {
                      Navigator.of(context).pop();
                    }
                  },
                ),
              ],
      ),
      body: Stack(
        children: [
          SafeArea(
            bottom: false,
            child: AppContentFrame(
              child: ListView(
                key: isOnboardingActive
                    ? OnboardingKeys.runChecklistArea
                    : null,
                padding: const EdgeInsets.fromLTRB(
                  AppLayout.gutter,
                  AppLayout.space12,
                  AppLayout.gutter,
                  _RunVerdictFooter.listBottomPadding,
                ),
                children: [
                  Card(
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        for (final (index, item) in items.indexed) ...[
                          if (index > 0) const _ItemDivider(),
                          KeyedSubtree(
                            key: isOnboardingActive && index == 0
                                ? OnboardingKeys.runFirstItemRow
                                : ValueKey(item.id),
                            child: Row(
                              children: [
                                Expanded(
                                  child: _ChecklistItemRow(
                                    itemId: item.id,
                                    label: item.label,
                                    checked: checklist.run.checkedItemIds
                                        .contains(item.id),
                                    onToggle:
                                        state.onboardingAllowsItemTap(
                                          checklist.id,
                                          item.id,
                                        )
                                        ? () => state.toggleItem(
                                            checklist.id,
                                            item.id,
                                          )
                                        : null,
                                  ),
                                ),
                                if (checklist.run.addedIds.contains(item.id))
                                  Padding(
                                    padding: const EdgeInsets.only(
                                      right: AppLayout.space8,
                                    ),
                                    child: TextButton(
                                      key: ValueKey('scope-${item.id}'),
                                      onPressed: () => showRunItemSheet(
                                        context,
                                        checklist,
                                        item: item,
                                      ),
                                      child: Text(
                                        checklist.run.temporaryIds.contains(
                                              item.id,
                                            )
                                            ? l.thisTime
                                            : l.everyTime,
                                        style: theme.textTheme.bodySmall,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                        if (!isOnboardingActive) ...[
                          const _ItemDivider(),
                          InkWell(
                            key: const ValueKey('add-run-item'),
                            onTap: () => showRunItemSheet(context, checklist),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppLayout.cardPadding,
                                vertical: AppLayout.space16,
                              ),
                              child: Row(
                                children: [
                                  SizedBox(
                                    width: 36,
                                    child: Icon(
                                      Icons.add,
                                      color: theme.colorScheme.primary,
                                    ),
                                  ),
                                  const SizedBox(width: AppLayout.space12),
                                  Expanded(
                                    child: Text(
                                      l.addItem,
                                      style: theme.textTheme.bodyLarge
                                          ?.copyWith(
                                            color: theme.colorScheme.primary,
                                          ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          _RunVerdictFooter(
            targetKey: isOnboardingActive ? OnboardingKeys.runVerdictBar : null,
            verdictLabel: showRemaining
                ? summary
                : state.verdictFor(checklist.id, l),
            emphasizedLabel: showRemaining
                ? l.leftToCheck(remaining)
                : checklist.isReady
                ? l.ready
                : l.notReady,
            detail: isOnboardingActive
                ? null
                : timestamp != null
                ? (checklist.isReady
                      ? l.lastChecked(checkTime(context, timestamp))
                      : l.startedCheck(checkTime(context, timestamp)))
                : null,
            progress: progress,
            progressColor: progressColor,
            progressBackgroundColor: theme.colorScheme.surfaceContainerHighest,
            textStyle: theme.textTheme.titleMedium,
            fadeColor: theme.scaffoldBackgroundColor,
            onLongPress: _usesLongPressReset
                ? () => _handleStartOver(checklist.id)
                : null,
            startOverAction: record != null
                ? TextButton(
                    onPressed: () => _showRecord(record),
                    child: Text(l.viewRecord),
                  )
                : started
                ? KeyedSubtree(
                    key: isOnboardingActive
                        ? OnboardingKeys.runResetButton
                        : null,
                    child: _StartOverIconButton(
                      turns: _startOverTurns,
                      onPressed: () => _handleStartOver(checklist.id),
                    ),
                  )
                : null,
          ),
        ],
      ),
    );
  }

  void _bindShakeDetectionIfNeeded() {
    if (!_prefersShakeReset) {
      return;
    }

    final stream = widget.shakeResetEvents ?? createShakeResetStream();
    _shakeSubscription = stream.listen(
      (_) {
        _handleStartOver(widget.checklistId);
      },
      onError: (error, stackTrace) {
        if (!mounted) {
          return;
        }

        if (_shakeUnavailable) {
          return;
        }

        setState(() {
          _shakeUnavailable = true;
        });
      },
      cancelOnError: false,
    );
  }

  Future<void> _handleStartOver(String checklistId) async {
    if (_isHandlingStartOver || _isStartOverPromptOpen) {
      return;
    }

    final state = AppScope.of(context);
    final original = state.checklists
        .where((c) => c.id == checklistId)
        .firstOrNull;
    if (original == null ||
        !original.run.started ||
        ModalRoute.of(context)?.isCurrent == false) {
      return;
    }

    _isHandlingStartOver = true;
    final shouldSkipConfirmation =
        state.isOnboardingActive &&
        state.onboardingStep == OnboardingStep.resetChecklist &&
        checklistId == widget.checklistId;

    try {
      if (!shouldSkipConfirmation) {
        _isStartOverPromptOpen = true;
        final confirmed = await _showStartOverSheet();
        _isStartOverPromptOpen = false;
        if (confirmed != true || !mounted) {
          return;
        }
      }

      if (state.checklists.where((c) => c.id == checklistId).firstOrNull?.run !=
          original.run) {
        return;
      }
      _startOverController.forward(from: 0);
      await state.startOver(checklistId);
      if (!mounted) {
        return;
      }

      if (shouldSkipConfirmation) {
        Navigator.of(context).pop();
      } else if (!original.isReady) {
        final replacement = state.checklistById(checklistId).run.id;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.l10n.restarted),
            action: SnackBarAction(
              label: context.l10n.undo,
              onPressed: () =>
                  state.undoRestart(checklistId, original.run, replacement),
            ),
          ),
        );
      }
    } finally {
      _isStartOverPromptOpen = false;
      _isHandlingStartOver = false;
    }
  }

  Future<bool?> _showStartOverSheet() {
    return showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        final l10n = sheetContext.l10n;
        final theme = Theme.of(sheetContext);

        return SafeArea(
          child: AppSheetFrame(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppLayout.space24,
                AppLayout.space8,
                AppLayout.space24,
                AppLayout.space24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.startOverChecklistQuestion,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: AppLayout.space20),
                  FilledButton(
                    onPressed: () => Navigator.of(sheetContext).pop(true),
                    child: Text(l10n.startOver),
                  ),
                  const SizedBox(height: AppLayout.space12),
                  TextButton(
                    onPressed: () => Navigator.of(sheetContext).pop(false),
                    child: Text(l10n.cancel),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showRecord(CompletionRecord record) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ScaffoldMessenger(
          child: RecordScreen(checklistId: widget.checklistId, record: record),
        ),
      ),
    );
  }

  Future<void> _showCompletionHistory(
    List<CompletionRecord> completionHistory,
  ) {
    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        final l10n = sheetContext.l10n;
        final theme = Theme.of(sheetContext);
        final materialL10n = MaterialLocalizations.of(sheetContext);
        final newestFirst = completionHistory.reversed.toList();

        return SafeArea(
          child: AppSheetFrame(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppLayout.space24,
                AppLayout.space8,
                AppLayout.space24,
                AppLayout.space24,
              ),
              child: Column(
                key: const ValueKey<String>('completion-history-sheet'),
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.completionHistory,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: AppLayout.space8),
                  Text(
                    l10n.completionCount(completionHistory.length),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppLayout.space16),
                  if (newestFirst.isEmpty)
                    Text(
                      l10n.noCompletionsYet,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyLarge,
                    )
                  else
                    Flexible(
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: newestFirst.length,
                        separatorBuilder: (_, _) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final record = newestFirst[index];
                          final completedAt = record.time.toLocal();
                          final date = materialL10n.formatFullDate(completedAt);
                          final time = materialL10n.formatTimeOfDay(
                            TimeOfDay.fromDateTime(completedAt),
                          );
                          return ListTile(
                            key: ValueKey<String>(
                              'completion-history-item-$index',
                            ),
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(Icons.check_circle_outline),
                            title: Text(date),
                            subtitle: Text(record.title ?? l10n.dateOnly),
                            onTap: () {
                              Navigator.pop(sheetContext);
                              _showRecord(record);
                            },
                            trailing: Text(time),
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _StartOverIconButton extends StatelessWidget {
  const _StartOverIconButton({required this.turns, required this.onPressed});

  final Animation<double> turns;
  final Future<void> Function() onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Tooltip(
      message: context.l10n.restartTooltip,
      child: SizedBox.square(
        dimension: AppLayout.headerHitTarget,
        child: InkResponse(
          key: const ValueKey<String>('run-start-over-button'),
          onTap: onPressed,
          radius: AppLayout.headerHitTarget / 2,
          containedInkWell: true,
          customBorder: const CircleBorder(),
          splashFactory: InkRipple.splashFactory,
          child: Center(
            child: RotationTransition(
              key: const ValueKey<String>('run-start-over-icon'),
              turns: turns,
              child: Icon(
                Icons.autorenew_rounded,
                size: AppLayout.space24,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.72),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ItemDivider extends StatelessWidget {
  const _ItemDivider();
  @override
  Widget build(BuildContext context) => const Divider(
    height: 1,
    indent: AppLayout.cardPadding,
    endIndent: AppLayout.cardPadding,
  );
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
  final Future<void> Function()? onToggle;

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
        tween: Tween<double>(
          begin: 1,
          end: 0.985,
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 40,
      ),
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 0.985,
          end: 1,
        ).chain(CurveTween(curve: Curves.elasticOut)),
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
    if (widget.onToggle == null) {
      return;
    }

    _pressController.forward(from: 0);
    await widget.onToggle!();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return MergeSemantics(
      child: InkWell(
        key: ValueKey<String>('checklist-item-row-${widget.itemId}'),
        splashFactory: NoSplash.splashFactory,
        overlayColor: const WidgetStatePropertyAll(Colors.transparent),
        highlightColor: Colors.transparent,
        hoverColor: Colors.transparent,
        onTap: widget.onToggle == null ? null : _handleToggle,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppLayout.cardPadding,
            vertical: AppLayout.space12,
          ),
          child: Row(
            children: [
              IgnorePointer(
                child: Checkbox(
                  key: ValueKey<String>(
                    'checklist-item-checkbox-${widget.itemId}',
                  ),
                  value: widget.checked,
                  onChanged: (_) {},
                  visualDensity: VisualDensity.compact,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  overlayColor: const WidgetStatePropertyAll(
                    Colors.transparent,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ),
              const SizedBox(width: AppLayout.space12),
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
            Text(label, style: textStyle),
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
                      borderRadius: BorderRadius.circular(AppLayout.pillRadius),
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

class _RunVerdictFooter extends StatelessWidget {
  const _RunVerdictFooter({
    this.targetKey,
    this.detail,
    required this.verdictLabel,
    required this.emphasizedLabel,
    required this.progress,
    required this.progressColor,
    required this.progressBackgroundColor,
    required this.textStyle,
    required this.fadeColor,
    this.onLongPress,
    this.startOverAction,
  });

  static const listBottomPadding = 192.0;

  final Key? targetKey;
  final String? detail;
  final String verdictLabel;
  final String emphasizedLabel;
  final double progress;
  final Color progressColor;
  final Color progressBackgroundColor;
  final TextStyle? textStyle;
  final Color fadeColor;
  final Future<void> Function()? onLongPress;
  final Widget? startOverAction;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      child: DecoratedBox(
        key: const ValueKey<String>('run-verdict-fade'),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              fadeColor.withValues(alpha: 0),
              fadeColor.withValues(alpha: 0.82),
              fadeColor,
            ],
            stops: const [0, 0.46, 0.78],
          ),
        ),
        child: SafeArea(
          top: false,
          child: AppContentFrame(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppLayout.gutter,
                AppLayout.space32 + AppLayout.space16,
                AppLayout.gutter,
                AppLayout.space24,
              ),
              child: _BottomLine(
                targetKey: targetKey,
                detail: detail,
                verdictLabel: verdictLabel,
                emphasizedLabel: emphasizedLabel,
                progress: progress,
                progressColor: progressColor,
                backgroundColor: progressBackgroundColor,
                textStyle: textStyle,
                onLongPress: onLongPress,
                trailingAction: startOverAction,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BottomLine extends StatelessWidget {
  const _BottomLine({
    this.targetKey,
    this.detail,
    required this.verdictLabel,
    required this.emphasizedLabel,
    required this.progress,
    required this.progressColor,
    required this.backgroundColor,
    required this.textStyle,
    this.onLongPress,
    this.trailingAction,
  });

  final Key? targetKey;
  final String? detail;
  final String verdictLabel;
  final String emphasizedLabel;
  final double progress;
  final Color progressColor;
  final Color backgroundColor;
  final TextStyle? textStyle;
  final Future<void> Function()? onLongPress;
  final Widget? trailingAction;

  @override
  Widget build(BuildContext context) {
    final baseStyle = textStyle ?? Theme.of(context).textTheme.titleLarge!;
    final trailingText = verdictLabel.replaceFirst(emphasizedLabel, '');
    final verdictSpan = TextSpan(
      style: baseStyle,
      children: [
        TextSpan(
          text: emphasizedLabel,
          style: baseStyle.copyWith(fontWeight: FontWeight.w700),
        ),
        TextSpan(
          text: trailingText,
          style: baseStyle.copyWith(fontWeight: FontWeight.w400),
        ),
      ],
    );

    return KeyedSubtree(
      key: targetKey,
      child: GestureDetector(
        key: const ValueKey<String>('run-hidden-reset-area'),
        behavior: HitTestBehavior.opaque,
        onLongPress: onLongPress,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              key: const ValueKey<String>('run-verdict-row'),
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text.rich(
                        verdictSpan,
                        key: const ValueKey<String>('run-verdict'),
                        textAlign: TextAlign.start,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (detail != null)
                        Text(
                          detail!,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                    ],
                  ),
                ),
                if (trailingAction != null) ...[
                  const SizedBox(width: AppLayout.space12),
                  trailingAction!,
                ],
              ],
            ),
            const SizedBox(height: AppLayout.space12),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppLayout.pillRadius),
              child: SizedBox(
                height: 8,
                width: double.infinity,
                child: LinearProgressIndicator(
                  value: progress,
                  valueColor: AlwaysStoppedAnimation<Color>(progressColor),
                  backgroundColor: backgroundColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
