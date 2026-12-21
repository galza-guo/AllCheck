import 'dart:async';

import 'package:checklist/src/app.dart';
import 'package:checklist/src/data/app_preferences_repository.dart';
import 'package:checklist/src/data/checklist_repository.dart';
import 'package:checklist/src/data/starter_checklists.dart';
import 'package:checklist/src/models/checklist.dart';
import 'package:checklist/src/models/checklist_item.dart';
import 'package:checklist/src/models/checklist_reminder.dart';
import 'package:checklist/src/models/onboarding_progress.dart';
import 'package:checklist/src/models/checklist_run.dart';
import 'package:checklist/src/onboarding/onboarding_keys.dart';
import 'package:checklist/src/screens/edit_screen.dart';
import 'package:checklist/src/screens/library_screen.dart';
import 'package:checklist/src/screens/run_screen.dart';
import 'package:checklist/src/state/app_state.dart';
import 'package:checklist/src/theme/app_layout.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'Command and a number opens the corresponding list on Mac',
    (tester) async {
      final state = AppState.initialForTesting(starterChecklists());
      await tester.pumpWidget(ChecklistApp(appState: state));
      await tester.pumpAndSettle();
      await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.digit2);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
      await tester.pumpAndSettle();
      expect(
        tester.widget<RunScreen>(find.byType(RunScreen)).checklistId,
        'send-email',
      );
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );

  testWidgets('Check again keeps the last record and starts with no ticks', (
    tester,
  ) async {
    final home = starterChecklists().first;
    final state = AppState.initialForTesting([home]);
    for (final item in home.items) {
      await state.toggleItem(home.id, item.id);
    }
    await tester.pumpWidget(ChecklistApp(appState: state));
    await tester.pumpAndSettle();
    expect(find.textContaining('Checked '), findsOneWidget);
    await tester.tap(find.text('Check again'));
    await tester.pumpAndSettle();
    expect(state.checklistById(home.id).checkedCount, 0);
    expect(state.checklistById(home.id).records, hasLength(1));
    await tester.tap(find.byKey(const ValueKey('completion-history-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('completion-history-item-0')));
    await tester.pumpAndSettle();
    expect(find.text('Add to future checks'), findsOneWidget);
    expect(find.text('Keys'), findsOneWidget);
  });

  testWidgets('centers a short library list when it fits on one screen', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final state = AppState.initialForTesting([
      _checklist(id: 'first', title: 'Leave Home'),
      _checklist(id: 'second', title: 'Send Email'),
    ]);

    await tester.pumpWidget(ChecklistApp(appState: state));

    final appBarBottom = tester.getBottomLeft(find.byType(AppBar)).dy;
    final firstRowTop = tester
        .getTopLeft(
          find.byKey(const ValueKey<String>('library-row-surface-first')),
        )
        .dy;

    expect(firstRowTop - appBarBottom, greaterThan(100));
  });

  testWidgets('keeps a tall library list top-aligned when it needs scrolling', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final state = AppState.initialForTesting([
      for (var index = 0; index < 9; index += 1)
        _checklist(id: 'list-$index', title: 'Checklist ${index + 1}'),
    ]);

    await tester.pumpWidget(ChecklistApp(appState: state));

    final appBarBottom = tester.getBottomLeft(find.byType(AppBar)).dy;
    final firstRowTop = tester
        .getTopLeft(
          find.byKey(const ValueKey<String>('library-row-surface-list-0')),
        )
        .dy;

    expect(firstRowTop - appBarBottom, lessThan(40));
  });

  testWidgets('shows Resume and the number left on an unfinished checklist', (
    tester,
  ) async {
    final checklist = _checklist(
      id: 'leave-home',
      title: 'Leave Home',
    ).copyWith(completionHistory: [DateTime(2026, 7, 19, 9)]);

    await tester.pumpWidget(
      ChecklistApp(appState: AppState.initialForTesting([checklist])),
    );

    expect(find.byKey(const ValueKey<String>('app-bar-logo')), findsOneWidget);
    expect(
      tester
          .widget<Image>(find.byKey(const ValueKey<String>('app-bar-logo')))
          .height,
      50,
    );
    expect(find.text('Leave Home'), findsOneWidget);
    expect(find.text('Completed once'), findsNothing);
    expect(
      tester.widget<Text>(find.text('Leave Home')).textAlign,
      TextAlign.start,
    );
    expect(find.text("Resume"), findsOneWidget);
    expect(find.textContaining("1 left"), findsOneWidget);
    expect(
      tester
          .getSize(
            find.byKey(
              const ValueKey<String>('library-row-surface-leave-home'),
            ),
          )
          .width,
      AppLayout.maxContentWidth,
    );
    expect(find.text('1 of 2 checked'), findsNothing);
    expect(find.text('Not ready to leave home'), findsNothing);
    expect(find.text('New checklist'), findsNothing);
    expect(find.byType(PopupMenuButton<Object?>), findsNothing);
    expect(find.byType(FloatingActionButton), findsNothing);
    expect(find.byType(OutlinedButton), findsOneWidget);
    expect(find.byIcon(Icons.add), findsOneWidget);
    expect(
      tester
          .widget<Scaffold>(find.byType(Scaffold))
          .floatingActionButtonLocation,
      FloatingActionButtonLocation.centerFloat,
    );
  });

  testWidgets('aligns header glyphs with the content guide', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(407, 652);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ChecklistApp(
        appState: AppState.initialForTesting([
          _checklist(id: 'leave-home', title: 'Leave Home'),
        ]),
      ),
    );

    final cardRect = tester.getRect(
      find.byKey(const ValueKey<String>('library-row-surface-leave-home')),
    );
    final settingsRect = tester.getRect(find.byIcon(Icons.settings_outlined));
    final settingsButtonRect = tester.getRect(
      find.widgetWithIcon(IconButton, Icons.settings_outlined),
    );
    final logoCenter = tester.getCenter(
      find.byKey(const ValueKey<String>('app-bar-logo')),
    );

    expect(settingsRect.right, closeTo(cardRect.right, 0.01));
    expect(settingsButtonRect.size, const Size.square(48));
    expect(settingsButtonRect.right, greaterThan(cardRect.right));
    expect(logoCenter.dx, closeTo(407 / 2, 0.01));
  });

  testWidgets('centers and caps content on a wide window', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(900, 700);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ChecklistApp(
        appState: AppState.initialForTesting([
          _checklist(id: 'leave-home', title: 'Leave Home'),
        ]),
      ),
    );

    final cardRect = tester.getRect(
      find.byKey(const ValueKey<String>('library-row-surface-leave-home')),
    );
    final settingsRect = tester.getRect(find.byIcon(Icons.settings_outlined));

    expect(cardRect.width, AppLayout.maxContentWidth);
    expect(cardRect.center.dx, 450);
    expect(settingsRect.right, closeTo(cardRect.right, 0.01));
  });

  testWidgets('shows a bell only beside checklists with active reminders', (
    tester,
  ) async {
    final remindedChecklist = _checklist(id: 'reminded', title: 'Leave Home')
        .copyWith(
          reminders: [
            ChecklistReminder(
              id: 'morning',
              scheduledAt: DateTime.now().add(const Duration(days: 1)),
            ),
          ],
        );
    final plainChecklist = _checklist(id: 'plain', title: 'Send Email');
    final pausedChecklist = _checklist(id: 'paused', title: 'Water Plants')
        .copyWith(
          reminders: [
            ChecklistReminder(
              id: 'evening',
              scheduledAt: DateTime.now().add(const Duration(days: 1)),
              isEnabled: false,
            ),
          ],
        );

    await tester.pumpWidget(
      ChecklistApp(
        appState: AppState.initialForTesting([
          remindedChecklist,
          plainChecklist,
          pausedChecklist,
        ]),
      ),
    );

    expect(
      find.byKey(const ValueKey<String>('library-reminder-reminded')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey<String>('library-reminder-plain')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey<String>('library-reminder-paused')),
      findsNothing,
    );
  });

  testWidgets('supports swipe actions and long-press reordering', (
    tester,
  ) async {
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

    expect(find.byIcon(Icons.reorder), findsNothing);
    final gesture = await tester.startGesture(
      tester.getCenter(
        find.byKey(const ValueKey<String>('library-drag-first')),
      ),
    );
    await tester.pump(const Duration(milliseconds: 600));
    await gesture.moveBy(const Offset(0, 180));
    await tester.pump(const Duration(milliseconds: 300));
    await gesture.up();
    await tester.pumpAndSettle();

    expect(state.checklists.last.title, 'Leave Home');

    final longPressGesture = await tester.startGesture(
      tester.getCenter(find.byKey(const ValueKey<String>('library-row-first'))),
    );
    await tester.pump(const Duration(milliseconds: 600));
    await longPressGesture.moveBy(const Offset(0, -180));
    await tester.pump(const Duration(milliseconds: 300));
    await longPressGesture.up();
    await tester.pumpAndSettle();

    expect(state.checklists.first.title, 'Leave Home');
  });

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
      expect(find.byType(FloatingActionButton), findsNothing);
      expect(
        tester
            .widget<OutlinedButton>(
              find.byKey(OnboardingKeys.libraryCreateButton),
            )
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
            .widget<OutlinedButton>(
              find.byKey(OnboardingKeys.libraryCreateButton),
            )
            .onPressed,
        isNotNull,
      );
      expect(
        tester.getCenter(find.byKey(OnboardingKeys.libraryCreateButton)),
        tester.getCenter(find.byType(OutlinedButton)),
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

  testWidgets('repeated final-create activation only pushes the editor once', (
    tester,
  ) async {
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

    navigatorKey.currentState!.pop();
    await tester.pumpAndSettle();

    expect(find.byType(EditScreen), findsNothing);
    expect(find.byType(LibraryScreen), findsOneWidget);
  });
}

Checklist _checklist({required String id, required String title}) {
  return Checklist(
    id: id,
    title: title,
    actionLabel: title.toLowerCase(),
    items: const [
      ChecklistItem(id: 'first-item', label: 'First item'),
      ChecklistItem(id: 'second-item', label: 'Second item'),
    ],
    run: ChecklistRun(
      checkedItemIds: {'first-item'},
      updatedAt: DateTime(2026, 3, 16),
    ),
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
