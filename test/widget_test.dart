import 'dart:async';

import 'package:checklist/src/app.dart';
import 'package:checklist/src/data/app_preferences_repository.dart';
import 'package:checklist/src/data/checklist_repository.dart';
import 'package:checklist/src/models/checklist.dart';
import 'package:checklist/src/models/checklist_item.dart';
import 'package:checklist/src/models/onboarding_progress.dart';
import 'package:checklist/src/models/checklist_run.dart';
import 'package:checklist/src/onboarding/onboarding_keys.dart';
import 'package:checklist/src/screens/edit_screen.dart';
import 'package:checklist/src/screens/library_screen.dart';
import 'package:checklist/src/screens/run_screen.dart';
import 'package:checklist/src/state/app_state.dart';
import 'package:checklist/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('exposes onboarding copy through app localizations', () {
    final english = lookupAppLocalizations(const Locale('en'));
    final chinese = lookupAppLocalizations(const Locale('zh'));

    expect(
      english.onboardingWelcome,
      "Welcome. Let's walk through one example so you can see how this works.",
    );
    expect(english.onboardingAccessibleWelcomeAction, 'Open Leave Home');
    expect(chinese.onboardingReadyContinue, '继续');
    expect(chinese.onboardingAccessibleCreateAction, '创建你自己的清单');
  });

  testWidgets('shows the onboarding welcome overlay on first launch', (
    tester,
  ) async {
    await tester.pumpWidget(
      ChecklistApp(
        appState: AppState.initialForTesting([
          Checklist(
            id: 'leave-home',
            title: 'Leave Home',
            actionLabel: 'leave home',
            items: const [ChecklistItem(id: 'keys', label: 'Keys')],
            run: ChecklistRun(
              checkedItemIds: const <String>{},
              updatedAt: DateTime(2026, 3, 16),
            ),
          ),
        ], onboardingProgress: OnboardingProgress.firstLaunch),
      ),
    );

    expect(find.text('AllCheck'), findsOneWidget);
    expect(find.text('Leave Home'), findsOneWidget);
    expect(find.byIcon(Icons.add), findsOneWidget);
    expect(find.text('New checklist'), findsNothing);
    expect(
      find.text(
        "Welcome. Let's walk through one example so you can see how this works.",
      ),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey<String>('onboarding-overlay')),
      findsOneWidget,
    );
  });

  testWidgets('overlay reacts when onboarding progress changes', (
    tester,
  ) async {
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
    final state = AppState.initialForTesting([
      checklist,
    ], onboardingProgress: OnboardingProgress.firstLaunch);

    await tester.pumpWidget(ChecklistApp(appState: state));

    expect(
      find.text(
        "Welcome. Let's walk through one example so you can see how this works.",
      ),
      findsOneWidget,
    );

    await state.handleChecklistOpened(checklist.id);
    await tester.pump();

    expect(
      find.text(
        "Welcome. Let's walk through one example so you can see how this works.",
      ),
      findsNothing,
    );
    expect(find.text('Start by checking one item.'), findsOneWidget);

    final completedState = AppState.initialForTesting(
      [checklist],
      onboardingProgress: const OnboardingProgress(
        hasSeenOnboarding: false,
        step: OnboardingStep.backToLibrary,
        hasShownLibraryPrompt: false,
      ),
    );

    await tester.pumpWidget(ChecklistApp(appState: completedState));
    expect(
      find.byKey(const ValueKey<String>('onboarding-overlay')),
      findsOneWidget,
    );

    await completedState.handleOnboardingCompleted();
    await tester.pump();

    expect(
      find.byKey(const ValueKey<String>('onboarding-overlay')),
      findsNothing,
    );
  });

  testWidgets(
    'accessible welcome action keeps navigation and onboarding state in sync',
    (tester) async {
      final semantics = tester.ensureSemantics();
      final navigatorKey = GlobalKey<NavigatorState>();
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
      final gate = Completer<void>();
      final state = DelayedOverlayActionAppState(
        checklists: [checklist],
        onboardingProgress: OnboardingProgress.firstLaunch,
        checklistOpenGate: gate,
      );

      await tester.pumpWidget(
        ChecklistApp(appState: state, navigatorKey: navigatorKey),
      );

      try {
        final welcomeAction = find.semantics.byLabel('Open Leave Home');
        tester.semantics.tap(welcomeAction);
        tester.semantics.tap(welcomeAction);
        await tester.pump();
        gate.complete();
        await tester.pumpAndSettle();

        expect(find.byType(RunScreen), findsOneWidget);
        expect(find.text('Keys'), findsOneWidget);
        expect(state.onboardingStep, OnboardingStep.checkFirstItem);
        expect(find.text('Start by checking one item.'), findsOneWidget);

        navigatorKey.currentState!.pop();
        await tester.pumpAndSettle();

        expect(find.byType(RunScreen), findsNothing);
        expect(find.byType(LibraryScreen), findsOneWidget);
      } finally {
        semantics.dispose();
      }
    },
  );

  testWidgets(
    'spotlight keeps the highlighted target tappable and blocks the dimmed rest',
    (tester) async {
      var highlightedTaps = 0;
      var blockedTaps = 0;
      final state = AppState.initialForTesting([
        Checklist(
          id: 'leave-home',
          title: 'Leave Home',
          actionLabel: 'leave home',
          items: const [ChecklistItem(id: 'keys', label: 'Keys')],
          run: ChecklistRun(
            checkedItemIds: const <String>{},
            updatedAt: DateTime(2026, 3, 16),
          ),
        ),
      ], onboardingProgress: OnboardingProgress.firstLaunch);

      await tester.pumpWidget(
        ChecklistApp(
          appState: state,
          home: Scaffold(
            body: SafeArea(
              child: Stack(
                children: [
                  Align(
                    alignment: Alignment.topCenter,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 24),
                      child: FilledButton(
                        key: OnboardingKeys.libraryLeaveHomeRow,
                        onPressed: () {
                          highlightedTaps += 1;
                        },
                        child: const Text('Highlighted target'),
                      ),
                    ),
                  ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(left: 24),
                      child: FilledButton(
                        key: const ValueKey<String>('blocked-target'),
                        onPressed: () {
                          blockedTaps += 1;
                        },
                        child: const Text('Blocked target'),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.byKey(OnboardingKeys.libraryLeaveHomeRow));
      await tester.pump();

      expect(highlightedTaps, 1);

      await tester.tap(
        find.byKey(const ValueKey<String>('blocked-target')),
        warnIfMissed: false,
      );
      await tester.pump();

      expect(blockedTaps, 0);
    },
  );

  testWidgets(
    'background semantics are suppressed while onboarding is active but the current step still exposes an accessible action',
    (tester) async {
      final semantics = tester.ensureSemantics();

      final state = AppState.initialForTesting([
        Checklist(
          id: 'leave-home',
          title: 'Leave Home',
          actionLabel: 'leave home',
          items: const [ChecklistItem(id: 'keys', label: 'Keys')],
          run: ChecklistRun(
            checkedItemIds: const <String>{},
            updatedAt: DateTime(2026, 3, 16),
          ),
        ),
      ], onboardingProgress: OnboardingProgress.firstLaunch);

      await tester.pumpWidget(
        ChecklistApp(
          appState: state,
          home: Scaffold(
            body: SafeArea(
              child: Stack(
                children: [
                  Align(
                    alignment: Alignment.topCenter,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 24),
                      child: FilledButton(
                        key: OnboardingKeys.libraryLeaveHomeRow,
                        onPressed: () {},
                        child: const Text('Highlighted target'),
                      ),
                    ),
                  ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(left: 24),
                      child: FilledButton(
                        key: const ValueKey<String>('blocked-semantics-target'),
                        onPressed: () {},
                        child: const Text('Blocked semantics target'),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      try {
        expect(
          find.bySemanticsLabel(
            "Welcome. Let's walk through one example so you can see how this works.",
          ),
          findsOneWidget,
        );
        expect(find.bySemanticsLabel('Highlighted target'), findsNothing);
        expect(find.bySemanticsLabel('Blocked semantics target'), findsNothing);
        final accessibleAction = find.bySemanticsLabel('Open Leave Home');
        expect(accessibleAction, findsOneWidget);
        final semanticsData = tester
            .getSemantics(accessibleAction)
            .getSemanticsData();
        expect(semanticsData.label, 'Open Leave Home');
        expect(semanticsData.hasAction(SemanticsAction.tap), isTrue);
        expect(semanticsData.flagsCollection.isButton, isTrue);
      } finally {
        semantics.dispose();
      }
    },
  );

  testWidgets(
    'accessible final action opens the editor and completes onboarding',
    (tester) async {
      final semantics = tester.ensureSemantics();
      final navigatorKey = GlobalKey<NavigatorState>();
      final gate = Completer<void>();
      final state = DelayedOverlayActionAppState(
        checklists: [
          Checklist(
            id: 'leave-home',
            title: 'Leave Home',
            actionLabel: 'leave home',
            items: const [ChecklistItem(id: 'keys', label: 'Keys')],
            run: ChecklistRun(
              checkedItemIds: const <String>{},
              updatedAt: DateTime(2026, 3, 16),
            ),
          ),
        ],
        onboardingProgress: const OnboardingProgress(
          hasSeenOnboarding: false,
          step: OnboardingStep.backToLibrary,
          hasShownLibraryPrompt: false,
        ),
        onboardingCompleteGate: gate,
      );

      await tester.pumpWidget(
        ChecklistApp(
          appState: state,
          home: const _PushRunOnMount(),
          navigatorKey: navigatorKey,
        ),
      );
      await tester.pumpAndSettle();

      try {
        expect(find.byType(RunScreen), findsOneWidget);

        final finalAction = find.semantics.byLabel('Create your own checklist');
        tester.semantics.tap(finalAction);
        tester.semantics.tap(finalAction);
        await tester.pump();
        gate.complete();
        await tester.pumpAndSettle();

        expect(find.byType(EditScreen), findsOneWidget);
        expect(state.isOnboardingActive, isFalse);
        expect(
          find.byKey(const ValueKey<String>('onboarding-overlay')),
          findsNothing,
        );

        navigatorKey.currentState!.pop();
        await tester.pumpAndSettle();

        expect(find.byType(EditScreen), findsNothing);
        expect(find.byType(LibraryScreen), findsOneWidget);
      } finally {
        semantics.dispose();
      }
    },
  );
}

class _PushRunOnMount extends StatefulWidget {
  const _PushRunOnMount();

  @override
  State<_PushRunOnMount> createState() => _PushRunOnMountState();
}

class _PushRunOnMountState extends State<_PushRunOnMount> {
  bool _didPush = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_didPush) {
      return;
    }

    _didPush = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }

      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => const RunScreen(checklistId: 'leave-home'),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return const LibraryScreen();
  }
}

class DelayedOverlayActionAppState extends AppState {
  DelayedOverlayActionAppState({
    required super.checklists,
    required super.onboardingProgress,
    this.checklistOpenGate,
    this.onboardingCompleteGate,
  }) : super(
         repository: ChecklistRepository.inMemory(checklists),
         preferencesRepository: AppPreferencesRepository.inMemory(
           onboardingProgress,
         ),
       );

  final Completer<void>? checklistOpenGate;
  final Completer<void>? onboardingCompleteGate;

  @override
  Future<void> handleChecklistOpened(String checklistId) async {
    if (checklistOpenGate != null) {
      await checklistOpenGate!.future;
    }
    await super.handleChecklistOpened(checklistId);
  }

  @override
  Future<void> handleOnboardingCompleted() async {
    if (onboardingCompleteGate != null) {
      await onboardingCompleteGate!.future;
    }
    await super.handleOnboardingCompleted();
  }
}
