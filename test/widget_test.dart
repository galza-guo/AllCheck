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
    final japanese = lookupAppLocalizations(const Locale('ja'));
    final korean = lookupAppLocalizations(const Locale('ko'));

    expect(
      english.onboardingWelcome,
      "Welcome to AllCheck. Tap Leave Home to try your first checklist.",
    );
    expect(english.onboardingFinishList, 'Check all items.');
    expect(english.onboardingReadyState, "You're ready to leave home.");
    expect(english.onboardingBackToLibrary, 'Back to your checklists.');
    expect(english.onboardingCreatePrompt, 'Now make your own.');
    expect(english.onboardingFinalFinish, "You're all set!");
    expect(english.onboardingAccessibleWelcomeAction, 'Open Leave Home');
    expect(chinese.onboardingFinishList, '把所有项目都勾选。');
    expect(chinese.onboardingReadyContinue, '继续');
    expect(chinese.onboardingAccessibleCreateAction, '创建你自己的清单');
    expect(japanese.onboardingReadyContinue, '続ける');
    expect(japanese.readyTo('外出する'), '準備完了: 外出する');
    expect(korean.onboardingReadyContinue, '계속');
    expect(korean.readyTo('외출하기'), '준비 완료: 외출하기');
    expect(AppLocalizations.supportedLocales, const [
      Locale('en'),
      Locale('ja'),
      Locale('ko'),
      Locale('zh'),
    ]);
  });

  testWidgets('applies larger global type and app bar icon sizing', (
    tester,
  ) async {
    double? bodyMediumSize;
    double? titleMediumSize;
    double? appBarActionIconSize;

    await tester.pumpWidget(
      ChecklistApp(
        appState: AppState.initialForTesting(const []),
        home: Scaffold(
          appBar: AppBar(
            actions: [
              Builder(
                builder: (context) {
                  appBarActionIconSize = Theme.of(
                    context,
                  ).appBarTheme.actionsIconTheme?.size;
                  return const SizedBox.shrink();
                },
              ),
            ],
          ),
          body: Builder(
            builder: (context) {
              final theme = Theme.of(context);
              bodyMediumSize = theme.textTheme.bodyMedium?.fontSize;
              titleMediumSize = theme.textTheme.titleMedium?.fontSize;
              return const SizedBox.shrink();
            },
          ),
        ),
      ),
    );

    expect(bodyMediumSize, 16);
    expect(titleMediumSize, 18);
    expect(appBarActionIconSize, 26);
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

    expect(find.byKey(const ValueKey<String>('app-bar-logo')), findsOneWidget);
    expect(find.text('Leave Home'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsNothing);
    expect(find.byType(OutlinedButton), findsOneWidget);
    expect(find.byIcon(Icons.add), findsOneWidget);
    expect(find.text('New checklist'), findsNothing);
    expect(
      find.text(
        "Welcome to AllCheck. Tap Leave Home to try your first checklist.",
      ),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey<String>('onboarding-overlay')),
      findsOneWidget,
    );
  });

  testWidgets(
    'automatically advances from the library return confirmation to the create step',
    (tester) async {
      final state = AppState.initialForTesting(
        [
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
      );

      await tester.pumpWidget(ChecklistApp(appState: state));

      expect(find.text('Back to your checklists.'), findsOneWidget);
      expect(state.onboardingStep, OnboardingStep.backToLibrary);

      await tester.pump(const Duration(milliseconds: 900));

      expect(state.onboardingStep, OnboardingStep.createChecklist);
      expect(find.text('Now make your own.'), findsOneWidget);
    },
  );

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
        "Welcome to AllCheck. Tap Leave Home to try your first checklist.",
      ),
      findsOneWidget,
    );

    await state.handleChecklistOpened(checklist.id);
    await tester.pump();

    expect(
      find.text(
        "Welcome to AllCheck. Tap Leave Home to try your first checklist.",
      ),
      findsNothing,
    );
    expect(find.text('Start by checking one item.'), findsOneWidget);

    final completedState = AppState.initialForTesting(
      [checklist],
      onboardingProgress: const OnboardingProgress(
        hasSeenOnboarding: false,
        step: OnboardingStep.editorCompletion,
        hasShownLibraryPrompt: true,
      ),
    );

    await tester.pumpWidget(
      ChecklistApp(appState: completedState, home: const EditScreen()),
    );
    expect(
      find.byKey(const ValueKey<String>('onboarding-overlay')),
      findsOneWidget,
    );
    expect(find.text("You're all set!"), findsOneWidget);
    expect(
      find.byKey(const ValueKey<String>('onboarding-scrim')),
      findsNothing,
    );
    await tester.pump(const Duration(milliseconds: 1800));

    expect(find.text("You're all set!"), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1200));
    await tester.pump();

    expect(
      find.byKey(const ValueKey<String>('onboarding-overlay')),
      findsNothing,
    );
    expect(completedState.isOnboardingActive, isFalse);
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

      final messageBox = find.byKey(
        const ValueKey<String>('onboarding-message-box'),
      );
      final targetRect = tester.getRect(
        find.byKey(OnboardingKeys.libraryLeaveHomeRow),
      );
      final messageRect = tester.getRect(messageBox);
      final verticalGap = (messageRect.top - targetRect.bottom).abs();

      expect(verticalGap, lessThan(140));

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
    'finish checklist step places the message box inside the highlighted list area near the lower right',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final state = AppState.initialForTesting(
        [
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
          step: OnboardingStep.finishChecklist,
          hasShownLibraryPrompt: false,
        ),
      );

      await tester.pumpWidget(
        ChecklistApp(
          appState: state,
          home: Scaffold(
            body: Stack(
              children: [
                Align(
                  alignment: const Alignment(0, -0.35),
                  child: Container(
                    key: OnboardingKeys.runChecklistArea,
                    width: 360,
                    height: 220,
                    color: Colors.white,
                  ),
                ),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 24),
                    child: Container(
                      key: OnboardingKeys.runVerdictBar,
                      width: 220,
                      height: 48,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );

      final messageRect = tester.getRect(
        find.byKey(const ValueKey<String>('onboarding-message-box')),
      );
      final contentRect = tester.getRect(
        find.byKey(OnboardingKeys.runChecklistArea),
      );
      final highlightRect = contentRect.inflate(14);

      expect(messageRect.overlaps(highlightRect), isTrue);
      expect(messageRect.right, lessThanOrEqualTo(highlightRect.right));
      expect(messageRect.bottom, lessThanOrEqualTo(highlightRect.bottom));
      expect(messageRect.right, greaterThan(highlightRect.center.dx));
      expect(messageRect.center.dy, greaterThan(highlightRect.center.dy));
    },
  );

  testWidgets(
    'ready, reset, and create steps keep the message box comfortably above their highlighted targets',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      tester.view.padding = const FakeViewPadding(top: 59, bottom: 34);
      addTearDown(() {
        tester.binding.setSurfaceSize(null);
        tester.view.resetPadding();
      });

      Future<void> pumpStep({
        required OnboardingStep step,
        required GlobalKey targetKey,
      }) async {
        final state = AppState.initialForTesting(
          [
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
          onboardingProgress: OnboardingProgress(
            hasSeenOnboarding: false,
            step: step,
            hasShownLibraryPrompt: true,
          ),
        );

        await tester.pumpWidget(
          ChecklistApp(
            appState: state,
            home: Scaffold(
              body: Stack(
                children: [
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 32),
                      child: Container(
                        key: targetKey,
                        width: 220,
                        height: 52,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }

      for (final entry in <(OnboardingStep, GlobalKey)>[
        (OnboardingStep.readyState, OnboardingKeys.runVerdictBar),
        (OnboardingStep.resetChecklist, OnboardingKeys.runResetButton),
        (OnboardingStep.createChecklist, OnboardingKeys.libraryCreateButton),
      ]) {
        await pumpStep(step: entry.$1, targetKey: entry.$2);

        final messageRect = tester.getRect(
          find.byKey(const ValueKey<String>('onboarding-message-box')),
        );
        final targetRect = tester.getRect(find.byKey(entry.$2));

        expect(
          messageRect.bottom,
          lessThanOrEqualTo(targetRect.top - 48),
          reason:
              'Expected ${entry.$1} message box to sit comfortably above its target',
        );
      }
    },
  );

  testWidgets(
    'all highlighted onboarding steps keep the message box clear of the highlighted bounds',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      tester.view.padding = const FakeViewPadding(top: 59, bottom: 34);
      addTearDown(() {
        tester.binding.setSurfaceSize(null);
        tester.view.resetPadding();
      });

      Future<void> pumpStep({
        required OnboardingStep step,
        required GlobalKey targetKey,
        required Alignment alignment,
        required Size size,
      }) async {
        final state = AppState.initialForTesting(
          [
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
          onboardingProgress: OnboardingProgress(
            hasSeenOnboarding: false,
            step: step,
            hasShownLibraryPrompt: true,
          ),
        );

        await tester.pumpWidget(
          ChecklistApp(
            appState: state,
            home: Scaffold(
              body: SafeArea(
                child: Stack(
                  children: [
                    Align(
                      alignment: alignment,
                      child: Container(
                        key: targetKey,
                        width: size.width,
                        height: size.height,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }

      final cases =
          <
            ({
              OnboardingStep step,
              GlobalKey key,
              Alignment alignment,
              Size size,
              bool shouldOverlap,
              bool shouldSitAbove,
            })
          >[
            (
              step: OnboardingStep.welcome,
              key: OnboardingKeys.libraryLeaveHomeRow,
              alignment: const Alignment(0, -0.7),
              size: const Size(260, 64),
              shouldOverlap: false,
              shouldSitAbove: false,
            ),
            (
              step: OnboardingStep.checkFirstItem,
              key: OnboardingKeys.runFirstItemRow,
              alignment: const Alignment(0, -0.6),
              size: const Size(280, 64),
              shouldOverlap: false,
              shouldSitAbove: false,
            ),
            (
              step: OnboardingStep.uncheckFirstItem,
              key: OnboardingKeys.runFirstItemRow,
              alignment: const Alignment(0, -0.6),
              size: const Size(280, 64),
              shouldOverlap: false,
              shouldSitAbove: false,
            ),
            (
              step: OnboardingStep.finishChecklist,
              key: OnboardingKeys.runChecklistArea,
              alignment: Alignment.center,
              size: const Size(360, 180),
              shouldOverlap: true,
              shouldSitAbove: false,
            ),
            (
              step: OnboardingStep.readyState,
              key: OnboardingKeys.runVerdictBar,
              alignment: const Alignment(0, 0.85),
              size: const Size(240, 56),
              shouldOverlap: false,
              shouldSitAbove: true,
            ),
            (
              step: OnboardingStep.resetChecklist,
              key: OnboardingKeys.runResetButton,
              alignment: const Alignment(0, 0.75),
              size: const Size(56, 56),
              shouldOverlap: false,
              shouldSitAbove: true,
            ),
            (
              step: OnboardingStep.createChecklist,
              key: OnboardingKeys.libraryCreateButton,
              alignment: const Alignment(0, 0.88),
              size: const Size(56, 56),
              shouldOverlap: false,
              shouldSitAbove: true,
            ),
          ];

      for (final testCase in cases) {
        await pumpStep(
          step: testCase.step,
          targetKey: testCase.key,
          alignment: testCase.alignment,
          size: testCase.size,
        );

        final messageRect = tester.getRect(
          find.byKey(const ValueKey<String>('onboarding-message-box')),
        );
        final targetRect = tester.getRect(find.byKey(testCase.key));

        expect(
          messageRect.overlaps(targetRect),
          testCase.shouldOverlap,
          reason: testCase.shouldOverlap
              ? 'Expected ${testCase.step} message box to overlap target'
              : 'Expected ${testCase.step} message box not to overlap target',
        );

        if (testCase.shouldSitAbove) {
          expect(
            messageRect.bottom,
            lessThanOrEqualTo(targetRect.top - 8),
            reason: 'Expected ${testCase.step} message box above target',
          );
        }
      }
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
            "Welcome to AllCheck. Tap Leave Home to try your first checklist.",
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
    'accessible create action opens the editor and then the final step auto-completes',
    (tester) async {
      final semantics = tester.ensureSemantics();
      final navigatorKey = GlobalKey<NavigatorState>();
      final state = AppState.initialForTesting(
        [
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
          step: OnboardingStep.createChecklist,
          hasShownLibraryPrompt: true,
        ),
      );

      await tester.pumpWidget(
        ChecklistApp(appState: state, navigatorKey: navigatorKey),
      );
      await tester.pumpAndSettle();

      try {
        final finalAction = find.semantics.byLabel('Create your own checklist');
        tester.semantics.tap(finalAction);
        await tester.pumpAndSettle();

        expect(find.byType(EditScreen), findsOneWidget);
        expect(find.text("You're all set!"), findsOneWidget);
        expect(
          find.byKey(const ValueKey<String>('onboarding-scrim')),
          findsNothing,
        );
        expect(state.isOnboardingActive, isTrue);
        await tester.pump(const Duration(milliseconds: 1800));
        expect(find.text("You're all set!"), findsOneWidget);
        await tester.pump(const Duration(milliseconds: 1400));
        await tester.pump();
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
