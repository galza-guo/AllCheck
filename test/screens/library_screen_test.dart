import 'dart:async';

import 'package:checklist/src/app.dart';
import 'package:checklist/src/data/app_preferences_repository.dart';
import 'package:checklist/src/data/checklist_repository.dart';
import 'package:checklist/src/data/starter_checklists.dart';
import 'package:checklist/src/models/checklist.dart';
import 'package:checklist/src/models/checklist_item.dart';
import 'package:checklist/src/models/onboarding_progress.dart';
import 'package:checklist/src/models/checklist_run.dart';
import 'package:checklist/src/onboarding/onboarding_keys.dart';
import 'package:checklist/src/screens/edit_screen.dart';
import 'package:checklist/src/screens/library_screen.dart';
import 'package:checklist/src/screens/run_screen.dart';
import 'package:checklist/src/state/app_state.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows only checklist names on the library screen', (
    tester,
  ) async {
    final checklist = Checklist(
      id: 'leave-home',
      title: 'Leave Home',
      actionLabel: 'leave home',
      items: const [
        ChecklistItem(id: 'keys', label: 'Keys'),
        ChecklistItem(id: 'wallet', label: 'Wallet'),
      ],
      run: ChecklistRun(
        checkedItemIds: {'keys'},
        updatedAt: DateTime(2026, 3, 16),
      ),
    );

    await tester.pumpWidget(
      ChecklistApp(appState: AppState.initialForTesting([checklist])),
    );

    expect(find.text('AllCheck'), findsOneWidget);
    expect(find.text('Leave Home'), findsOneWidget);
    expect(
      tester.widget<Text>(find.text('Leave Home')).textAlign,
      TextAlign.center,
    );
    expect(
      tester
          .getSize(
            find.byKey(
              const ValueKey<String>('library-row-surface-leave-home'),
            ),
          )
          .width,
      greaterThan(700),
    );
    expect(find.text('1 of 2 checked'), findsNothing);
    expect(find.text('Not ready to leave home'), findsNothing);
    expect(find.text('New checklist'), findsNothing);
    expect(find.byType(PopupMenuButton<Object?>), findsNothing);
    expect(find.byIcon(Icons.add), findsOneWidget);
    expect(
      tester
          .widget<Scaffold>(find.byType(Scaffold))
          .floatingActionButtonLocation,
      FloatingActionButtonLocation.centerFloat,
    );
  });

  testWidgets(
    'supports swipe actions and long-press reordering in the library',
    (tester) async {
      final state = AppState.initialForTesting([
        Checklist(
          id: 'first',
          title: 'Leave Home',
          actionLabel: 'leave home',
          items: const [ChecklistItem(id: 'keys', label: 'Keys')],
          run: ChecklistRun(
            checkedItemIds: const <String>{},
            updatedAt: DateTime(2026, 3, 16),
          ),
        ),
        Checklist(
          id: 'second',
          title: 'Send Email',
          actionLabel: 'send email',
          items: const [ChecklistItem(id: 'subject', label: 'Subject')],
          run: ChecklistRun(
            checkedItemIds: const <String>{},
            updatedAt: DateTime(2026, 3, 16),
          ),
        ),
      ]);

      await tester.pumpWidget(ChecklistApp(appState: state));

      await tester.drag(
        find.byKey(const ValueKey<String>('library-row-first')),
        const Offset(260, 0),
      );
      await tester.pumpAndSettle();

      expect(find.text('Duplicate'), findsOneWidget);
      expect(find.byIcon(Icons.copy_rounded), findsNothing);
      await tester.tap(find.text('Duplicate'));
      await tester.pumpAndSettle();
      expect(state.checklists, hasLength(3));

      await tester.drag(
        find.byKey(const ValueKey<String>('library-row-second')),
        const Offset(-260, 0),
      );
      await tester.pumpAndSettle();

      expect(find.text('Delete'), findsOneWidget);
      expect(find.byIcon(Icons.delete_outline), findsNothing);
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(find.text('Delete checklist?'), findsOneWidget);
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(
        state.checklists.map((checklist) => checklist.title),
        isNot(contains('Send Email')),
      );

      final gesture = await tester.startGesture(
        tester.getCenter(
          find.byKey(const ValueKey<String>('library-row-first')),
        ),
      );
      await tester.pump(const Duration(milliseconds: 600));
      await gesture.moveBy(const Offset(0, 180));
      await tester.pump(const Duration(milliseconds: 300));
      await gesture.up();
      await tester.pumpAndSettle();

      expect(state.checklists.last.title, 'Leave Home');
    },
  );

  testWidgets(
    'uses the guided onboarding library state when onboarding is active',
    (tester) async {
      final firstLaunchState = AppState.initialForTesting(
        starterChecklists(),
        onboardingProgress: OnboardingProgress.firstLaunch,
      );

      await tester.pumpWidget(ChecklistApp(appState: firstLaunchState));

      expect(find.byType(ReorderableListView), findsNothing);
      expect(find.byType(Slidable), findsNothing);
      expect(
        tester
            .widget<FloatingActionButton>(find.byType(FloatingActionButton))
            .onPressed,
        isNull,
      );

      final finalStepState = AppState.initialForTesting(
        starterChecklists(),
        onboardingProgress: const OnboardingProgress(
          hasSeenOnboarding: false,
          step: OnboardingStep.createChecklist,
          hasShownLibraryPrompt: true,
        ),
      );

      await tester.pumpWidget(ChecklistApp(appState: finalStepState));

      expect(
        tester
            .widget<FloatingActionButton>(find.byType(FloatingActionButton))
            .onPressed,
        isNotNull,
      );
      expect(
        tester.getCenter(find.byKey(OnboardingKeys.libraryCreateButton)),
        tester.getCenter(find.byType(FloatingActionButton)),
      );
    },
  );

  testWidgets(
    'repeated welcome-row activation only pushes the onboarding run screen once',
    (tester) async {
      final gate = Completer<void>();
      final navigatorKey = GlobalKey<NavigatorState>();
      final state = DelayedNavigationAppState(
        checklists: starterChecklists(),
        onboardingProgress: OnboardingProgress.firstLaunch,
        checklistOpenGate: gate,
      );

      await tester.pumpWidget(
        ChecklistApp(appState: state, navigatorKey: navigatorKey),
      );

      final leaveHomeFinder = find.byKey(
        const ValueKey<String>('library-row-leave-home'),
      );
      await tester.tap(leaveHomeFinder, warnIfMissed: false);
      await tester.tap(leaveHomeFinder, warnIfMissed: false);
      await tester.pump();
      gate.complete();
      await tester.pumpAndSettle();

      expect(find.byType(RunScreen), findsOneWidget);

      navigatorKey.currentState!.pop();
      await tester.pumpAndSettle();

      expect(find.byType(RunScreen), findsNothing);
      expect(find.byType(LibraryScreen), findsOneWidget);
    },
  );

  testWidgets(
    'repeated final-create activation only pushes the editor once',
    (tester) async {
      final gate = Completer<void>();
      final navigatorKey = GlobalKey<NavigatorState>();
      final state = DelayedNavigationAppState(
        checklists: starterChecklists(),
        onboardingProgress: const OnboardingProgress(
          hasSeenOnboarding: false,
          step: OnboardingStep.createChecklist,
          hasShownLibraryPrompt: true,
        ),
        createChecklistGate: gate,
      );

      await tester.pumpWidget(
        ChecklistApp(appState: state, navigatorKey: navigatorKey),
      );

      final createFinder = find.byKey(OnboardingKeys.libraryCreateButton);
      await tester.tap(createFinder, warnIfMissed: false);
      await tester.tap(createFinder, warnIfMissed: false);
      await tester.pump();
      gate.complete();
      await tester.pumpAndSettle();

      expect(find.byType(EditScreen), findsOneWidget);
      expect(state.isOnboardingActive, isFalse);

      navigatorKey.currentState!.pop();
      await tester.pumpAndSettle();

      expect(find.byType(EditScreen), findsNothing);
      expect(find.byType(LibraryScreen), findsOneWidget);
    },
  );
}

class DelayedNavigationAppState extends AppState {
  DelayedNavigationAppState({
    required super.checklists,
    required super.onboardingProgress,
    this.checklistOpenGate,
    this.createChecklistGate,
  }) : super(
         repository: ChecklistRepository.inMemory(checklists),
         preferencesRepository: AppPreferencesRepository.inMemory(
           onboardingProgress,
         ),
       );

  final Completer<void>? checklistOpenGate;
  final Completer<void>? createChecklistGate;

  @override
  Future<void> handleChecklistOpened(String checklistId) async {
    if (checklistOpenGate != null) {
      await checklistOpenGate!.future;
    }
    await super.handleChecklistOpened(checklistId);
  }

  @override
  Future<void> handleCreateChecklistOpened() async {
    if (createChecklistGate != null) {
      await createChecklistGate!.future;
    }
    await super.handleCreateChecklistOpened();
  }
}
