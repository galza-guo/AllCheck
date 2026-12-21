import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_slidable/flutter_slidable.dart';

import '../about/app_metadata.dart';
import '../app_scope.dart';
import '../l10n.dart';
import '../models/checklist.dart';
import '../models/onboarding_progress.dart';
import '../onboarding/onboarding_keys.dart';
import '../state/app_state.dart';
import '../theme/app_layout.dart';
import '../widgets/app_page.dart';
import '../widgets/check_time.dart';
import 'edit_screen.dart';
import 'run_screen.dart';
import 'settings_screen.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({
    super.key,
    this.appMetadataProvider = const PackageInfoAppMetadataProvider(),
  });

  final AppMetadataProvider appMetadataProvider;

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  static const _appBarLogoKey = ValueKey<String>('app-bar-logo');
  static const _listHorizontalPadding = AppLayout.gutter;
  static const _listTopPadding = AppLayout.space12;
  static const _listBottomPadding = 112.0;
  static const _rowGap = AppLayout.space16;
  static const _rowHorizontalPadding = AppLayout.cardPadding;
  static const _rowVerticalPadding = AppLayout.cardPadding;
  static const _createButtonSize = AppLayout.primaryActionSize;

  static Widget _reorderProxyDecorator(
    Widget child,
    int index,
    Animation<double> animation,
  ) => child;

  bool _openingRun = false;
  bool _isOpeningOnboardingChecklist = false;
  bool _isOpeningCreateScreen = false;
  bool _isOpeningSettingsScreen = false;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final checklists = state.checklists;
    final isOnboardingActive = state.isOnboardingActive;

    final library = Scaffold(
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      appBar: AllCheckAppBar(
        automaticallyImplyLeading: false,
        title: Semantics(
          label: context.l10n.appName,
          image: true,
          child: ExcludeSemantics(
            child: Image.asset(
              'assets/branding/allset_wordmark.png',
              key: _appBarLogoKey,
              height: 50,
              fit: BoxFit.contain,
              filterQuality: FilterQuality.high,
            ),
          ),
        ),
        actions: isOnboardingActive
            ? null
            : [
                IconButton(
                  icon: const Icon(Icons.settings_outlined),
                  tooltip: context.l10n.settings,
                  onPressed: _openSettingsScreen,
                ),
              ],
      ),
      body: SafeArea(
        child: AppContentFrame(
          child: checklists.isEmpty
              ? const _EmptyLibrary()
              : LayoutBuilder(
                  builder: (context, constraints) {
                    final topPadding = _libraryTopPadding(
                      context,
                      constraints,
                      checklists,
                    );

                    if (isOnboardingActive) {
                      return ListView.builder(
                        padding: _listPadding(topPadding),
                        itemCount: checklists.length,
                        itemBuilder: (context, index) {
                          final checklist = checklists[index];
                          return _buildOnboardingRow(
                            state: state,
                            checklist: checklist,
                          );
                        },
                      );
                    }

                    return ReorderableListView.builder(
                      padding: _listPadding(topPadding),
                      proxyDecorator: _reorderProxyDecorator,
                      buildDefaultDragHandles: false,
                      itemCount: checklists.length,
                      itemBuilder: (context, index) {
                        final checklist = checklists[index];
                        return _buildReorderableRow(
                          context: context,
                          state: state,
                          checklist: checklist,
                          index: index,
                        );
                      },
                      onReorder: state.reorderChecklists,
                    );
                  },
                ),
        ),
      ),
      floatingActionButton: _LibraryCreateButton(
        buttonKey: OnboardingKeys.libraryCreateButton,
        label: context.l10n.newChecklist,
        onPressed: !state.onboardingShowsLibraryFab ? null : _openCreateScreen,
      ),
    );
    if (isOnboardingActive ||
        Theme.of(context).platform != TargetPlatform.macOS) {
      return library;
    }
    const digits = [
      LogicalKeyboardKey.digit1,
      LogicalKeyboardKey.digit2,
      LogicalKeyboardKey.digit3,
      LogicalKeyboardKey.digit4,
      LogicalKeyboardKey.digit5,
      LogicalKeyboardKey.digit6,
      LogicalKeyboardKey.digit7,
      LogicalKeyboardKey.digit8,
      LogicalKeyboardKey.digit9,
    ];
    return CallbackShortcuts(
      bindings: {
        for (final (index, c) in checklists.take(digits.length).indexed)
          SingleActivator(digits[index], meta: true): () {
            if (ModalRoute.of(context)?.isCurrent == true) {
              _openRun(state, c.id);
            }
          },
      },
      child: Focus(autofocus: true, child: library),
    );
  }

  Future<void> _openOnboardingChecklist(String checklistId) async {
    final state = AppScope.of(context);
    if (_isOpeningOnboardingChecklist ||
        !state.onboardingAllowsChecklistOpen(checklistId)) {
      return;
    }

    _isOpeningOnboardingChecklist = true;
    try {
      await state.handleChecklistOpened(checklistId);
      if (!mounted || state.onboardingStep != OnboardingStep.checkFirstItem) {
        return;
      }

      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => RunScreen(
            checklistId: checklistId,
            hiddenResetMode: state.hiddenResetMode,
          ),
        ),
      );
    } finally {
      _isOpeningOnboardingChecklist = false;
    }
  }

  Future<void> _openCreateScreen() async {
    final state = AppScope.of(context);
    if (_isOpeningCreateScreen || !state.onboardingShowsLibraryFab) {
      return;
    }

    _isOpeningCreateScreen = true;
    try {
      if (state.isOnboardingActive) {
        await state.handleCreateChecklistOpened();
        if (!mounted ||
            state.onboardingStep != OnboardingStep.editorCompletion) {
          return;
        }
      }

      if (!mounted) {
        return;
      }

      await Navigator.of(
        context,
      ).push(MaterialPageRoute<void>(builder: (_) => const EditScreen()));
    } finally {
      _isOpeningCreateScreen = false;
    }
  }

  Future<void> _openSettingsScreen() async {
    final state = AppScope.of(context);
    if (_isOpeningSettingsScreen || state.isOnboardingActive) {
      return;
    }

    _isOpeningSettingsScreen = true;
    try {
      final result = await Navigator.of(context).push<SettingsScreenResult>(
        MaterialPageRoute<SettingsScreenResult>(
          builder: (_) =>
              SettingsScreen(appMetadataProvider: widget.appMetadataProvider),
        ),
      );
      if (!mounted || result != SettingsScreenResult.replayOnboarding) {
        return;
      }

      await state.replayOnboarding();
    } finally {
      _isOpeningSettingsScreen = false;
    }
  }

  EdgeInsets _listPadding(double topPadding) {
    return EdgeInsets.fromLTRB(
      _listHorizontalPadding,
      topPadding,
      _listHorizontalPadding,
      _listBottomPadding,
    );
  }

  double _libraryTopPadding(
    BuildContext context,
    BoxConstraints constraints,
    List<Checklist> checklists,
  ) {
    final contentHeight = _libraryContentHeight(
      context,
      constraints,
      checklists,
    );
    final centeredTopPadding =
        (constraints.maxHeight - _listBottomPadding - contentHeight) / 2;

    return math.max(_listTopPadding, centeredTopPadding);
  }

  double _libraryContentHeight(
    BuildContext context,
    BoxConstraints constraints,
    List<Checklist> checklists,
  ) {
    var totalHeight = 0.0;
    for (final checklist in checklists) {
      totalHeight += _estimateChecklistRowHeight(
        context,
        constraints,
        checklist.title,
        hasReminder: checklist.hasActiveReminders,
        hasDetail: checklist.run.started || checklist.lastCompleted != null,
      );
    }

    if (checklists.length > 1) {
      totalHeight += (checklists.length - 1) * _rowGap;
    }

    return totalHeight;
  }

  double _estimateChecklistRowHeight(
    BuildContext context,
    BoxConstraints constraints,
    String title, {
    required bool hasReminder,
    required bool hasDetail,
  }) {
    final theme = Theme.of(context);
    final textStyle =
        theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600) ??
        const TextStyle(fontSize: 16, fontWeight: FontWeight.w600);
    final rowTextWidth = math.max(
      0.0,
      constraints.maxWidth -
          (_listHorizontalPadding * 2) -
          (_rowHorizontalPadding * 2) -
          (hasReminder ? 28 : 0),
    );
    final painter = TextPainter(
      text: TextSpan(text: title, style: textStyle),
      textAlign: TextAlign.center,
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: null,
    )..layout(maxWidth: rowTextWidth);

    final height = painter.height + (_rowVerticalPadding * 2);
    painter.dispose();
    return height + (hasDetail ? AppLayout.space24 : 0);
  }

  Widget _buildOnboardingRow({
    required AppState state,
    required Checklist checklist,
  }) {
    return Padding(
      key: ValueKey<String>('library-row-${checklist.id}'),
      padding: const EdgeInsets.only(bottom: _rowGap),
      child: KeyedSubtree(
        key: checklist.id == 'leave-home'
            ? OnboardingKeys.libraryLeaveHomeRow
            : null,
        child: _ChecklistRow(
          rowId: checklist.id,
          title: checklist.title,
          hasReminder: checklist.hasActiveReminders,
          onTap: state.onboardingAllowsChecklistOpen(checklist.id)
              ? () => _openOnboardingChecklist(checklist.id)
              : null,
        ),
      ),
    );
  }

  Widget _buildReorderableRow({
    required BuildContext context,
    required AppState state,
    required Checklist checklist,
    required int index,
  }) {
    return Padding(
      key: ValueKey<String>(checklist.id),
      padding: const EdgeInsets.only(bottom: _rowGap),
      child: ReorderableDelayedDragStartListener(
        key: ValueKey('library-drag-${checklist.id}'),
        index: index,
        child: Slidable(
          key: ValueKey<String>('library-row-${checklist.id}'),
          startActionPane: ActionPane(
            motion: const BehindMotion(),
            extentRatio: 0.34,
            children: [
              SlidableAction(
                onPressed: (_) async {
                  await state.duplicateChecklist(
                    checklist.id,
                    duplicateTitle: context.l10n.duplicateChecklistTitle(
                      checklist.title,
                    ),
                  );
                  if (!context.mounted) {
                    return;
                  }
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(context.l10n.checklistDuplicated)),
                  );
                },
                backgroundColor: Theme.of(
                  context,
                ).colorScheme.secondaryContainer,
                foregroundColor: Theme.of(
                  context,
                ).colorScheme.onSecondaryContainer,
                label: context.l10n.duplicate,
                borderRadius: BorderRadius.circular(AppLayout.cardRadius),
                spacing: 0,
              ),
            ],
          ),
          endActionPane: ActionPane(
            motion: const BehindMotion(),
            extentRatio: 0.34,
            children: [
              SlidableAction(
                onPressed: (_) async {
                  final confirmed = await showDialog<bool>(
                    context: context,
                    builder: (dialogContext) {
                      return AlertDialog(
                        title: Text(context.l10n.deleteChecklistQuestion),
                        content: Text(context.l10n.cannotUndo),
                        actions: [
                          TextButton(
                            onPressed: () =>
                                Navigator.of(dialogContext).pop(false),
                            child: Text(context.l10n.cancel),
                          ),
                          TextButton(
                            onPressed: () =>
                                Navigator.of(dialogContext).pop(true),
                            style: TextButton.styleFrom(
                              foregroundColor: Theme.of(
                                context,
                              ).colorScheme.error,
                            ),
                            child: Text(context.l10n.delete),
                          ),
                        ],
                      );
                    },
                  );

                  if (confirmed == true) {
                    await state.deleteChecklist(checklist.id);
                  }
                },
                backgroundColor: Theme.of(context).colorScheme.errorContainer,
                foregroundColor: Theme.of(context).colorScheme.onErrorContainer,
                label: context.l10n.delete,
                borderRadius: BorderRadius.circular(AppLayout.cardRadius),
                spacing: 0,
              ),
            ],
          ),
          child: _ChecklistRow(
            rowId: checklist.id,
            title: checklist.title,
            hasReminder: checklist.hasActiveReminders,
            checklist: checklist,
            onTap: () => _openRun(state, checklist.id),
          ),
        ),
      ),
    );
  }

  Future<void> _openRun(AppState state, String id) async {
    if (_openingRun) return;
    _openingRun = true;
    try {
      await state.openForUse(id);
      if (!mounted || !state.checklists.any((c) => c.id == id)) return;
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => RunScreen(
            checklistId: id,
            hiddenResetMode: state.hiddenResetMode,
          ),
        ),
      );
    } finally {
      _openingRun = false;
    }
  }
}

class _LibraryCreateButton extends StatelessWidget {
  const _LibraryCreateButton({
    required this.buttonKey,
    required this.label,
    this.onPressed,
  });

  final Key buttonKey;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Tooltip(
      message: label,
      child: OutlinedButton(
        key: buttonKey,
        onPressed: onPressed,
        style: ButtonStyle(
          fixedSize: const WidgetStatePropertyAll(
            Size.square(_LibraryScreenState._createButtonSize),
          ),
          padding: const WidgetStatePropertyAll(EdgeInsets.zero),
          backgroundColor: const WidgetStatePropertyAll(Colors.transparent),
          side: WidgetStateProperty.resolveWith((states) {
            final color = states.contains(WidgetState.disabled)
                ? theme.colorScheme.outlineVariant.withValues(alpha: 0.45)
                : theme.colorScheme.outlineVariant.withValues(alpha: 0.9);
            return BorderSide(color: color, width: 1.2);
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            return states.contains(WidgetState.disabled)
                ? theme.colorScheme.outline.withValues(alpha: 0.4)
                : theme.colorScheme.outline.withValues(alpha: 0.82);
          }),
          overlayColor: WidgetStateProperty.resolveWith((states) {
            if (!states.contains(WidgetState.pressed) &&
                !states.contains(WidgetState.hovered) &&
                !states.contains(WidgetState.focused)) {
              return Colors.transparent;
            }
            return theme.colorScheme.outlineVariant.withValues(alpha: 0.12);
          }),
          shape: const WidgetStatePropertyAll(CircleBorder()),
          tapTargetSize: MaterialTapTargetSize.padded,
          visualDensity: VisualDensity.standard,
        ),
        child: Icon(
          Icons.add,
          size: AppLayout.primaryActionIconSize,
          semanticLabel: label,
        ),
      ),
    );
  }
}

class _ChecklistRow extends StatelessWidget {
  const _ChecklistRow({
    required this.rowId,
    required this.title,
    required this.onTap,
    this.hasReminder = false,
    this.checklist,
  });

  final String rowId;
  final String title;
  final VoidCallback? onTap;
  final bool hasReminder;
  final Checklist? checklist;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final c = checklist;
    final l = context.l10n;
    final active = c != null && c.run.started && !c.isReady;
    final completed = c?.lastCompleted;
    final action = active
        ? l.resumeCheck
        : (completed != null || c?.isReady == true)
        ? l.checkAgain
        : l.startCheck;
    final detail = active
        ? '${l.leftToCheck(c.remaining)} · ${l.startedCheck(checkTime(context, c.run.startedAt ?? c.run.updatedAt))}'
        : completed == null
        ? null
        : l.lastChecked(checkTime(context, completed));
    final heading = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Text(
            active ? c.runTitle : title,
            textAlign: c == null ? TextAlign.center : TextAlign.start,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        if (hasReminder) ...[
          const SizedBox(width: AppLayout.space8),
          Icon(
            Icons.notifications_none_outlined,
            key: ValueKey('library-reminder-$rowId'),
            size: AppLayout.compactIconSize,
            semanticLabel: l.reminderHeading,
          ),
        ],
      ],
    );
    return Card(
      key: ValueKey('library-row-surface-$rowId'),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppLayout.cardPadding),
          child: c == null
              ? Center(child: heading)
              : LayoutBuilder(
                  builder: (context, bounds) {
                    final stacked =
                        bounds.maxWidth < 245 ||
                        MediaQuery.textScalerOf(context).scale(16) > 20;
                    final description = Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        heading,
                        if (detail != null) ...[
                          const SizedBox(height: AppLayout.space8),
                          Text(
                            detail,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ],
                    );
                    final link = Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            action,
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: theme.colorScheme.primary,
                            ),
                          ),
                        ),
                        Icon(
                          Icons.chevron_right,
                          size: 20,
                          color: theme.colorScheme.primary,
                        ),
                      ],
                    );
                    if (stacked) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          description,
                          const SizedBox(height: AppLayout.space8),
                          link,
                        ],
                      );
                    }
                    return Row(
                      children: [
                        Expanded(child: description),
                        const SizedBox(width: AppLayout.space12),
                        ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: bounds.maxWidth * 0.4,
                          ),
                          child: link,
                        ),
                      ],
                    );
                  },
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
        padding: const EdgeInsets.all(AppLayout.space32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.checklist_rounded,
              size: 56,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: AppLayout.space16),
            Text(
              context.l10n.createFirstChecklist,
              style: theme.textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppLayout.space8),
            Text(
              context.l10n.libraryEmptyBody,
              style: theme.textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
