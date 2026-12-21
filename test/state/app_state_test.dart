import 'package:checklist/src/data/app_preferences_repository.dart';
import 'package:checklist/src/data/checklist_repository.dart';
import 'package:checklist/src/data/starter_checklists.dart';
import 'package:checklist/l10n/app_localizations.dart';
import 'package:checklist/src/models/app_settings.dart';
import 'package:checklist/src/models/checklist.dart';
import 'package:checklist/src/models/checklist_item.dart';
import 'package:checklist/src/models/onboarding_progress.dart';
import 'package:checklist/src/models/checklist_run.dart';
import 'package:checklist/src/state/app_state.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

final _englishLocalizations = lookupAppLocalizations(const Locale('en'));

void main() {
  test('returns readiness verdict and progress from checked items', () async {
    final checklist = Checklist(
      id: 'send-email',
      title: 'Send Email',
      actionLabel: 'send email',
      items: const [
        ChecklistItem(id: 'recipient', label: 'Recipient'),
        ChecklistItem(id: 'subject', label: 'Subject'),
      ],
      run: ChecklistRun(
        checkedItemIds: {'recipient'},
        updatedAt: DateTime(2026, 3, 16),
      ),
    );

    final state = AppState.initialForTesting([checklist]);

    expect(state.progressFor(checklist.id), 0.5);
    expect(
      state.verdictFor(checklist.id, _englishLocalizations),
      'Not ready to send email',
    );

    await state.toggleItem(checklist.id, 'subject');

    expect(state.progressFor(checklist.id), 1.0);
    expect(
      state.verdictFor(checklist.id, _englishLocalizations),
      'Ready to send email',
    );
  });

  test('bootstraps starter checklists when storage is empty', () async {
    final state = await AppState.bootstrap(
      repository: ChecklistRepository.inMemory(),
      preferencesRepository: AppPreferencesRepository.inMemory(),
    );

    expect(
      state.checklists.map((checklist) => checklist.title),
      contains('Leave Home'),
    );
    expect(
      state.checklists.map((checklist) => checklist.title),
      contains('Send Email'),
    );
    expect(
      state.checklists.map((checklist) => checklist.title),
      contains('Send Document'),
    );
    expect(state.isOnboardingActive, isFalse);
    expect(state.onboardingStep, OnboardingStep.complete);
  });

  test('localizes starter checklists for Japanese and Korean', () {
    final japanese = starterChecklists(
      lookupAppLocalizations(const Locale('ja')),
    );
    final korean = starterChecklists(
      lookupAppLocalizations(const Locale('ko')),
    );

    expect(japanese.first.title, '外出前');
    expect(japanese.first.items.first.label, '鍵');
    expect(korean.first.title, '외출 전');
    expect(korean.first.items.first.label, '열쇠');
  });

  test(
    'completes onboarding when stored checklists do not include Leave Home',
    () async {
      final repository = ChecklistRepository.inMemory([
        starterChecklists()[1],
        starterChecklists()[2],
      ]);
      final preferencesRepository = AppPreferencesRepository.inMemory(
        OnboardingProgress.firstLaunch,
      );

      final state = await AppState.bootstrap(
        repository: repository,
        preferencesRepository: preferencesRepository,
      );

      expect(state.isOnboardingActive, isFalse);
      expect(state.onboardingStep, OnboardingStep.complete);
      expect(state.onboardingAllowsChecklistOpen('send-email'), isTrue);
      expect(
        await preferencesRepository.loadOnboardingProgress(),
        OnboardingProgress.completed,
      );
    },
  );

  test(
    'completes onboarding when Leave Home exists but has no items',
    () async {
      final repository = ChecklistRepository.inMemory([
        Checklist(
          id: 'leave-home',
          title: 'Leave Home',
          actionLabel: 'leave home',
          items: const [],
          run: ChecklistRun(
            checkedItemIds: const <String>{},
            updatedAt: DateTime(2026, 3, 17),
          ),
        ),
        starterChecklists()[1],
      ]);
      final preferencesRepository = AppPreferencesRepository.inMemory(
        OnboardingProgress.firstLaunch,
      );

      final state = await AppState.bootstrap(
        repository: repository,
        preferencesRepository: preferencesRepository,
      );

      expect(state.isOnboardingActive, isFalse);
      expect(state.onboardingStep, OnboardingStep.complete);
      expect(state.onboardingAllowsChecklistOpen('send-email'), isTrue);
      expect(
        await preferencesRepository.loadOnboardingProgress(),
        OnboardingProgress.completed,
      );
    },
  );

  test('startOver clears the current run state', () async {
    final checklist = Checklist(
      id: 'leave-home',
      title: 'Leave Home',
      actionLabel: 'leave home',
      items: const [
        ChecklistItem(id: 'keys', label: 'Keys'),
        ChecklistItem(id: 'wallet', label: 'Wallet'),
      ],
      run: ChecklistRun(
        checkedItemIds: {'keys', 'wallet'},
        updatedAt: DateTime(2026, 3, 16),
      ),
    );

    final state = AppState.initialForTesting([checklist]);

    await state.startOver(checklist.id);

    expect(state.progressFor(checklist.id), 0);
    expect(
      state.verdictFor(checklist.id, _englishLocalizations),
      'Not ready to leave home',
    );
    expect(state.checklistById(checklist.id).run.checkedItemIds, isEmpty);
  });

  test(
    'records one completion per run and preserves history on reset',
    () async {
      final checklist = Checklist(
        id: 'leave-home',
        title: 'Leave Home',
        actionLabel: 'leave home',
        items: const [ChecklistItem(id: 'keys', label: 'Keys')],
        run: ChecklistRun(
          checkedItemIds: const <String>{},
          updatedAt: DateTime(2026, 3, 16),
        ),
      );
      final state = AppState.initialForTesting([checklist]);

      await state.toggleItem(checklist.id, 'keys');
      final firstCompletion = state.checklistById(checklist.id);
      expect(firstCompletion.completionCount, 1);
      expect(firstCompletion.run.completedAt, isNotNull);

      await state.toggleItem(checklist.id, 'keys');
      await state.toggleItem(checklist.id, 'keys');
      expect(state.checklistById(checklist.id).completionCount, 1);

      await state.startOver(checklist.id);
      final resetChecklist = state.checklistById(checklist.id);
      expect(resetChecklist.completionCount, 1);
      expect(resetChecklist.run.completedAt, isNull);

      await state.toggleItem(checklist.id, 'keys');
      expect(state.checklistById(checklist.id).completionCount, 2);
    },
  );

  test('setItemChecked is idempotent and records completion once', () async {
    final checklist = Checklist(
      id: 'leave-home',
      title: 'Leave Home',
      actionLabel: 'leave home',
      items: const [ChecklistItem(id: 'keys', label: 'Keys')],
      run: ChecklistRun(
        checkedItemIds: const <String>{},
        updatedAt: DateTime(2026, 3, 16),
      ),
    );
    final state = AppState.initialForTesting([checklist]);
    final changedAt = DateTime(2026, 3, 17);

    expect(
      await state.setItemChecked(
        checklist.id,
        'keys',
        true,
        changedAt: changedAt,
      ),
      isTrue,
    );
    expect(
      await state.setItemChecked(
        checklist.id,
        'keys',
        true,
        changedAt: changedAt,
      ),
      isTrue,
    );

    expect(state.checklistById(checklist.id).completionCount, 1);
  });

  test('setItemChecked rejects stale and unknown watch changes', () async {
    final checklist = Checklist(
      id: 'leave-home',
      title: 'Leave Home',
      actionLabel: 'leave home',
      items: const [ChecklistItem(id: 'keys', label: 'Keys')],
      run: ChecklistRun(
        checkedItemIds: const <String>{},
        updatedAt: DateTime(2026, 3, 17),
      ),
    );
    final state = AppState.initialForTesting([checklist]);

    expect(
      await state.setItemChecked(
        checklist.id,
        'keys',
        true,
        changedAt: DateTime(2026, 3, 16),
        rejectStaleChange: true,
      ),
      isFalse,
    );
    expect(await state.setItemChecked(checklist.id, 'missing', true), isFalse);
    expect(await state.setItemChecked('missing', 'keys', true), isFalse);
    expect(state.checklistById(checklist.id).run.checkedItemIds, isEmpty);
  });

  test('watch reset clears a current run but rejects a stale reset', () async {
    final completion = DateTime(2026, 3, 17);
    final checklist = Checklist(
      id: 'leave-home',
      title: 'Leave Home',
      actionLabel: 'leave home',
      items: const [ChecklistItem(id: 'keys', label: 'Keys')],
      run: ChecklistRun(
        checkedItemIds: const {'keys'},
        updatedAt: completion,
        completedAt: completion,
      ),
      completionHistory: [completion],
    );
    final state = AppState.initialForTesting([checklist]);

    expect(
      await state.resetChecklistFromWatch(
        checklist.id,
        changedAt: DateTime(2026, 3, 16),
      ),
      isFalse,
    );
    expect(state.checklistById(checklist.id).run.checkedItemIds, {'keys'});

    final resetAt = DateTime(2026, 3, 18);
    expect(
      await state.resetChecklistFromWatch(checklist.id, changedAt: resetAt),
      isTrue,
    );
    final resetChecklist = state.checklistById(checklist.id);
    expect(resetChecklist.run.checkedItemIds, isEmpty);
    expect(resetChecklist.run.completedAt, isNull);
    expect(resetChecklist.run.updatedAt, resetAt);
    expect(resetChecklist.completionHistory, [completion]);
    expect(await state.resetChecklistFromWatch('missing'), isFalse);
  });

  test('duplicateChecklist copies structure with a fresh run', () async {
    final completedAt = DateTime(2026, 3, 15);
    final checklist = Checklist(
      id: 'send-email',
      title: 'Send Email',
      actionLabel: 'send email',
      items: const [
        ChecklistItem(id: 'recipient', label: 'Recipient'),
        ChecklistItem(id: 'subject', label: 'Subject'),
      ],
      run: ChecklistRun(
        checkedItemIds: {'recipient'},
        updatedAt: DateTime(2026, 3, 16),
      ),
      completionHistory: [completedAt],
    );

    final state = AppState.initialForTesting([checklist]);

    final duplicate = await state.duplicateChecklist(
      checklist.id,
      duplicateTitle: _englishLocalizations.duplicateChecklistTitle(
        checklist.title,
      ),
    );

    expect(state.checklists, hasLength(2));
    expect(duplicate.id, isNot(checklist.id));
    expect(duplicate.title, 'Send Email Copy');
    expect(duplicate.actionLabel, checklist.actionLabel);
    expect(duplicate.run.checkedItemIds, isEmpty);
    expect(duplicate.completionHistory, isEmpty);
    expect(duplicate.items.map((item) => item.label).toList(), [
      'Recipient',
      'Subject',
    ]);
  });

  test('persists locale mode and hidden reset mode changes', () async {
    final preferencesRepository = AppPreferencesRepository.inMemory();
    final state = AppState.initialForTesting(
      starterChecklists(),
      preferencesRepository: preferencesRepository,
    );

    await state.setLocaleMode(AppLocaleMode.korean);
    await state.setHiddenResetMode(HiddenResetMode.longPress);

    expect(state.localeMode, AppLocaleMode.korean);
    expect(state.hiddenResetMode, HiddenResetMode.longPress);
    expect(
      await preferencesRepository.loadPreferences(),
      const AppPreferences(
        onboardingProgress: OnboardingProgress.completed,
        localeMode: AppLocaleMode.korean,
        hiddenResetMode: HiddenResetMode.longPress,
      ),
    );
  });

  test(
    'replayOnboarding restores the starter leave-home checklist when missing',
    () async {
      final repository = ChecklistRepository.inMemory([
        starterChecklists()[1],
        starterChecklists()[2],
      ]);
      final preferencesRepository = AppPreferencesRepository.inMemory(
        const AppPreferences(onboardingProgress: OnboardingProgress.completed),
      );
      final state = AppState(
        repository: repository,
        preferencesRepository: preferencesRepository,
        checklists: await repository.loadAll(),
        onboardingProgress: OnboardingProgress.completed,
      );

      await state.replayOnboarding();

      expect(state.isOnboardingActive, isTrue);
      expect(state.onboardingStep, OnboardingStep.welcome);
      expect(state.checklists.first.id, 'leave-home');
      expect(state.checklists.first.items.map((item) => item.label).toList(), [
        'Keys',
        'Wallet',
        'Phone',
        'Headphones',
      ]);
      expect(
        await preferencesRepository.loadPreferences(),
        const AppPreferences(
          onboardingProgress: OnboardingProgress.firstLaunch,
        ),
      );
    },
  );

  test(
    'replayOnboarding replaces an empty leave-home checklist with the starter',
    () async {
      final repository = ChecklistRepository.inMemory([
        Checklist(
          id: 'leave-home',
          title: 'Leave Home',
          actionLabel: 'leave home',
          items: const [],
          run: ChecklistRun(
            checkedItemIds: const <String>{},
            updatedAt: DateTime(2026, 3, 18),
          ),
        ),
        starterChecklists()[1],
      ]);
      final state = AppState(
        repository: repository,
        preferencesRepository: AppPreferencesRepository.inMemory(
          const AppPreferences(
            onboardingProgress: OnboardingProgress.completed,
          ),
        ),
        checklists: await repository.loadAll(),
        onboardingProgress: OnboardingProgress.completed,
      );

      await state.replayOnboarding();

      final restored = state.checklistById('leave-home');
      expect(restored.items, isNotEmpty);
      expect(restored.items.first.id, 'leave-home-item-0');
    },
  );

  test(
    'template edits keep the current steps and apply after restart',
    () async {
      final checklist = Checklist(
        id: 'send-document',
        title: 'Send Document',
        actionLabel: 'send document',
        items: const [
          ChecklistItem(id: 'filename', label: 'Correct file name'),
          ChecklistItem(id: 'comments', label: 'Comments removed'),
          ChecklistItem(id: 'formatting', label: 'Formatting checked'),
        ],
        run: ChecklistRun(
          checkedItemIds: {'filename', 'comments'},
          updatedAt: DateTime(2026, 3, 16),
        ),
      );

      final state = AppState.initialForTesting([checklist]);

      await state.updateChecklist(
        checklistId: checklist.id,
        title: 'Send Document',
        actionLabel: 'send document',
        itemLabels: const [
          'Correct file name',
          'Formatting checked',
          'Footnotes reviewed',
        ],
      );

      final updated = state.checklistById(checklist.id);

      expect(updated.items.map((item) => item.label).toList(), [
        'Correct file name',
        'Formatting checked',
        'Footnotes reviewed',
      ]);
      expect(updated.run.checkedItemIds, hasLength(2));
      expect(state.progressFor(checklist.id), closeTo(2 / 3, 0.0001));
      expect(
        state.verdictFor(checklist.id, _englishLocalizations),
        'Not ready to send document',
      );
      expect(
        updated.runItems
            .where((item) => updated.run.checkedItemIds.contains(item.id))
            .map((item) => item.label)
            .toList(),
        ['Correct file name', 'Comments removed'],
      );
      await state.startOver(checklist.id);
      expect(state.checklistById(checklist.id).checkedCount, 0);
      expect(state.checklistById(checklist.id).runItems, updated.items);
    },
  );

  test(
    'only allows opening Leave Home during welcome and persists the transition',
    () async {
      final preferencesRepository = AppPreferencesRepository.inMemory();
      final state = AppState.initialForTesting(
        starterChecklists(),
        onboardingProgress: OnboardingProgress.firstLaunch,
        preferencesRepository: preferencesRepository,
      );

      expect(state.onboardingAllowsChecklistOpen('leave-home'), isTrue);
      expect(state.onboardingAllowsChecklistOpen('send-email'), isFalse);
      expect(state.onboardingShowsLibraryFab, isFalse);

      await state.handleChecklistOpened('send-email');

      expect(state.onboardingStep, OnboardingStep.welcome);
      expect(
        await preferencesRepository.loadOnboardingProgress(),
        OnboardingProgress.firstLaunch,
      );

      await state.handleChecklistOpened('leave-home');

      expect(state.onboardingStep, OnboardingStep.checkFirstItem);
      expect(
        await preferencesRepository.loadOnboardingProgress(),
        const OnboardingProgress(
          hasSeenOnboarding: false,
          step: OnboardingStep.checkFirstItem,
          hasShownLibraryPrompt: false,
        ),
      );
    },
  );

  test('advances only on the expected item actions', () async {
    const checkFirstItemProgress = OnboardingProgress(
      hasSeenOnboarding: false,
      step: OnboardingStep.checkFirstItem,
      hasShownLibraryPrompt: false,
    );
    final preferencesRepository = AppPreferencesRepository.inMemory(
      checkFirstItemProgress,
    );
    final leaveHome = starterChecklists().first;
    final firstItemId = leaveHome.items.first.id;
    final secondItemId = leaveHome.items[1].id;
    final state = AppState.initialForTesting(
      starterChecklists(),
      onboardingProgress: checkFirstItemProgress,
      preferencesRepository: preferencesRepository,
    );

    expect(state.onboardingAllowsItemTap(leaveHome.id, firstItemId), isTrue);
    expect(state.onboardingAllowsItemTap(leaveHome.id, secondItemId), isFalse);

    await state.toggleItem(leaveHome.id, secondItemId);

    expect(state.onboardingStep, OnboardingStep.checkFirstItem);
    expect(
      await preferencesRepository.loadOnboardingProgress(),
      const OnboardingProgress(
        hasSeenOnboarding: false,
        step: OnboardingStep.checkFirstItem,
        hasShownLibraryPrompt: false,
      ),
    );

    await state.toggleItem(leaveHome.id, firstItemId);

    expect(state.onboardingStep, OnboardingStep.uncheckFirstItem);
    expect(
      await preferencesRepository.loadOnboardingProgress(),
      const OnboardingProgress(
        hasSeenOnboarding: false,
        step: OnboardingStep.uncheckFirstItem,
        hasShownLibraryPrompt: false,
      ),
    );

    await state.toggleItem(leaveHome.id, secondItemId);

    expect(state.onboardingStep, OnboardingStep.uncheckFirstItem);

    await state.toggleItem(leaveHome.id, firstItemId);

    expect(state.onboardingStep, OnboardingStep.finishChecklist);
    expect(
      await preferencesRepository.loadOnboardingProgress(),
      const OnboardingProgress(
        hasSeenOnboarding: false,
        step: OnboardingStep.finishChecklist,
        hasShownLibraryPrompt: false,
      ),
    );
  });

  test(
    'blocked onboarding item toggles do not mutate checklist state or persistence',
    () async {
      const checkFirstItemProgress = OnboardingProgress(
        hasSeenOnboarding: false,
        step: OnboardingStep.checkFirstItem,
        hasShownLibraryPrompt: false,
      );
      final checklists = starterChecklists();
      final repository = ChecklistRepository.inMemory(checklists);
      final preferencesRepository = AppPreferencesRepository.inMemory(
        checkFirstItemProgress,
      );
      final leaveHome = checklists.first;
      final blockedItemId = leaveHome.items[1].id;
      final state = AppState(
        repository: repository,
        preferencesRepository: preferencesRepository,
        checklists: checklists,
        onboardingProgress: checkFirstItemProgress,
      );

      await state.toggleItem(leaveHome.id, blockedItemId);

      expect(state.isItemChecked(leaveHome.id, blockedItemId), isFalse);
      expect(state.onboardingStep, OnboardingStep.checkFirstItem);
      expect((await repository.loadAll()).first.run.checkedItemIds, isEmpty);
    },
  );

  test(
    'blocked reset during onboarding does not mutate a non-onboarding checklist',
    () async {
      const resetChecklistProgress = OnboardingProgress(
        hasSeenOnboarding: false,
        step: OnboardingStep.resetChecklist,
        hasShownLibraryPrompt: false,
      );
      final checklists = starterChecklists();
      final repository = ChecklistRepository.inMemory([
        checklists.first,
        checklists[1].copyWith(
          run: ChecklistRun(
            checkedItemIds: {checklists[1].items.first.id},
            updatedAt: DateTime(2026, 3, 17),
          ),
        ),
        checklists[2],
      ]);
      final preferencesRepository = AppPreferencesRepository.inMemory(
        resetChecklistProgress,
      );
      final state = AppState(
        repository: repository,
        preferencesRepository: preferencesRepository,
        checklists: await repository.loadAll(),
        onboardingProgress: resetChecklistProgress,
      );
      final sendEmail = state.checklists.firstWhere(
        (checklist) => checklist.id == 'send-email',
      );

      expect(sendEmail.run.checkedItemIds, {sendEmail.items.first.id});

      await state.startOver(sendEmail.id);

      expect(state.checklistById(sendEmail.id).run.checkedItemIds, {
        sendEmail.items.first.id,
      });
      final persisted = await repository.loadAll();
      final persistedSendEmail = persisted.firstWhere(
        (checklist) => checklist.id == 'send-email',
      );
      expect(persistedSendEmail.run.checkedItemIds, {
        persistedSendEmail.items.first.id,
      });
      expect(state.onboardingStep, OnboardingStep.resetChecklist);
    },
  );

  test(
    'reaching ready, resetting, and completing onboarding persists each step',
    () async {
      const finishChecklistProgress = OnboardingProgress(
        hasSeenOnboarding: false,
        step: OnboardingStep.finishChecklist,
        hasShownLibraryPrompt: false,
      );
      final preferencesRepository = AppPreferencesRepository.inMemory(
        finishChecklistProgress,
      );
      final leaveHome = starterChecklists().first;
      final state = AppState.initialForTesting(
        starterChecklists(),
        onboardingProgress: finishChecklistProgress,
        preferencesRepository: preferencesRepository,
      );

      for (final item in leaveHome.items) {
        await state.toggleItem(leaveHome.id, item.id);
      }

      expect(state.onboardingStep, OnboardingStep.readyState);
      expect(state.onboardingAllowsReset, isFalse);
      expect(
        await preferencesRepository.loadOnboardingProgress(),
        const OnboardingProgress(
          hasSeenOnboarding: false,
          step: OnboardingStep.readyState,
          hasShownLibraryPrompt: false,
        ),
      );

      await state.startOver(leaveHome.id);

      expect(state.progressFor(leaveHome.id), 1);
      expect(state.onboardingStep, OnboardingStep.readyState);

      await state.handleReadyStepAcknowledged();

      expect(state.onboardingStep, OnboardingStep.resetChecklist);
      expect(state.onboardingAllowsReset, isTrue);
      expect(
        await preferencesRepository.loadOnboardingProgress(),
        const OnboardingProgress(
          hasSeenOnboarding: false,
          step: OnboardingStep.resetChecklist,
          hasShownLibraryPrompt: false,
        ),
      );

      await state.startOver(leaveHome.id);

      expect(state.onboardingStep, OnboardingStep.backToLibrary);
      expect(state.onboardingShowsLibraryFab, isFalse);
      expect(state.progressFor(leaveHome.id), 0);
      expect(
        await preferencesRepository.loadOnboardingProgress(),
        const OnboardingProgress(
          hasSeenOnboarding: false,
          step: OnboardingStep.backToLibrary,
          hasShownLibraryPrompt: false,
        ),
      );

      await state.handleLibraryReturnShown();

      expect(state.onboardingStep, OnboardingStep.createChecklist);
      expect(state.onboardingShowsLibraryFab, isTrue);
      expect(
        await preferencesRepository.loadOnboardingProgress(),
        const OnboardingProgress(
          hasSeenOnboarding: false,
          step: OnboardingStep.createChecklist,
          hasShownLibraryPrompt: true,
        ),
      );

      await state.handleCreateChecklistOpened();

      expect(state.onboardingStep, OnboardingStep.editorCompletion);
      expect(state.onboardingShowsLibraryFab, isFalse);
      expect(
        await preferencesRepository.loadOnboardingProgress(),
        const OnboardingProgress(
          hasSeenOnboarding: false,
          step: OnboardingStep.editorCompletion,
          hasShownLibraryPrompt: true,
        ),
      );

      await state.handleOnboardingCompleted();

      expect(state.isOnboardingActive, isFalse);
      expect(state.onboardingStep, OnboardingStep.complete);
      expect(
        await preferencesRepository.loadOnboardingProgress(),
        const OnboardingProgress(
          hasSeenOnboarding: true,
          step: OnboardingStep.complete,
          hasShownLibraryPrompt: true,
        ),
      );
    },
  );

  test(
    'ignores refined end-of-flow transitions when called from the wrong step',
    () async {
      final preferencesRepository = AppPreferencesRepository.inMemory(
        OnboardingProgress.firstLaunch,
      );
      final state = AppState.initialForTesting(
        starterChecklists(),
        onboardingProgress: OnboardingProgress.firstLaunch,
        preferencesRepository: preferencesRepository,
      );

      await state.handleLibraryReturnShown();
      await state.handleCreateChecklistOpened();
      await state.handleOnboardingCompleted();

      expect(state.onboardingStep, OnboardingStep.welcome);
      expect(
        await preferencesRepository.loadOnboardingProgress(),
        OnboardingProgress.firstLaunch,
      );
    },
  );
}
