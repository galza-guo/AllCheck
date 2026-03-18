import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';

import '../about/app_metadata.dart';
import '../app_scope.dart';
import '../l10n.dart';
import '../models/onboarding_progress.dart';
import '../onboarding/onboarding_keys.dart';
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
        title: Text(context.l10n.appName),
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
            : isOnboardingActive
            ? ListView.builder(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 112),
                itemCount: checklists.length,
                itemBuilder: (context, index) {
                  final checklist = checklists[index];
                  return Padding(
                    key: ValueKey<String>('library-row-${checklist.id}'),
                    padding: const EdgeInsets.only(bottom: 14),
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
                },
              )
            : ReorderableListView.builder(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 112),
                itemCount: checklists.length,
                itemBuilder: (context, index) {
                  final checklist = checklists[index];
                  return Padding(
                    key: ValueKey<String>(checklist.id),
                    padding: const EdgeInsets.only(bottom: 14),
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
                                  SnackBar(
                                    content: Text(
                                      context.l10n.checklistDuplicated,
                                    ),
                                  ),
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
                                      title: Text(
                                        context.l10n.deleteChecklistQuestion,
                                      ),
                                      content: Text(context.l10n.cannotUndo),
                                      actions: [
                                        TextButton(
                                          onPressed: () => Navigator.of(
                                            dialogContext,
                                          ).pop(false),
                                          child: Text(context.l10n.cancel),
                                        ),
                                        TextButton(
                                          onPressed: () => Navigator.of(
                                            dialogContext,
                                          ).pop(true),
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
                              backgroundColor: Theme.of(
                                context,
                              ).colorScheme.errorContainer,
                              foregroundColor: Theme.of(
                                context,
                              ).colorScheme.onErrorContainer,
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
                },
                onReorder: state.reorderChecklists,
              ),
      ),
      floatingActionButton: FloatingActionButton(
        key: OnboardingKeys.libraryCreateButton,
        onPressed: !state.onboardingShowsLibraryFab ? null : _openCreateScreen,
        child: const Icon(Icons.add),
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
        if (!mounted || state.onboardingStep != OnboardingStep.editorCompletion) {
          return;
        }
      }

      if (!mounted) {
        return;
      }

      await Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const EditScreen()),
      );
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
