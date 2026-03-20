import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';

import '../about/app_metadata.dart';
import '../app_scope.dart';
import '../l10n.dart';
import '../models/checklist.dart';
import '../models/onboarding_progress.dart';
import '../onboarding/onboarding_keys.dart';
import '../state/app_state.dart';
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
  static const _listHorizontalPadding = 20.0;
  static const _listTopPadding = 12.0;
  static const _listBottomPadding = 112.0;
  static const _rowGap = 14.0;
  static const _rowHorizontalPadding = 18.0;
  static const _rowVerticalPadding = 20.0;
  static const _createButtonSize = 56.0;

  bool _isOpeningOnboardingChecklist = false;
  bool _isOpeningCreateScreen = false;
  bool _isOpeningSettingsScreen = false;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final checklists = state.checklists;
    final isOnboardingActive = state.isOnboardingActive;

    return Scaffold(
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      appBar: AppBar(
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
      floatingActionButton: _LibraryCreateButton(
        buttonKey: OnboardingKeys.libraryCreateButton,
        label: context.l10n.newChecklist,
        onPressed: !state.onboardingShowsLibraryFab ? null : _openCreateScreen,
      ),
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
    String title,
  ) {
    final theme = Theme.of(context);
    final textStyle =
        theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600) ??
        const TextStyle(fontSize: 16, fontWeight: FontWeight.w600);
    final rowTextWidth = math.max(
      0.0,
      constraints.maxWidth -
          (_listHorizontalPadding * 2) -
          (_rowHorizontalPadding * 2),
    );
    final painter = TextPainter(
      text: TextSpan(text: title, style: textStyle),
      textAlign: TextAlign.center,
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: null,
    )..layout(maxWidth: rowTextWidth);

    return painter.height + (_rowVerticalPadding * 2);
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
        index: index,
        child: Slidable(
          key: ValueKey<String>('library-row-${checklist.id}'),
          startActionPane: ActionPane(
            motion: const BehindMotion(),
            extentRatio: 0.34,
            children: [
              SlidableAction(
                onPressed: (_) async {
                  await state.duplicateChecklist(checklist.id);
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
                borderRadius: BorderRadius.circular(24),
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
                borderRadius: BorderRadius.circular(24),
                spacing: 0,
              ),
            ],
          ),
          child: _ChecklistRow(
            rowId: checklist.id,
            title: checklist.title,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => RunScreen(
                    checklistId: checklist.id,
                    hiddenResetMode: state.hiddenResetMode,
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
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
        child: Icon(Icons.add, size: 28, semanticLabel: label),
      ),
    );
  }
}

class _ChecklistRow extends StatelessWidget {
  const _ChecklistRow({
    required this.rowId,
    required this.title,
    required this.onTap,
  });

  final String rowId;
  final String title;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Container(
          key: ValueKey<String>('library-row-surface-$rowId'),
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: theme.colorScheme.outlineVariant.withValues(alpha: 0.45),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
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
              context.l10n.createFirstChecklist,
              style: theme.textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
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
