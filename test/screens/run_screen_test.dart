import 'dart:async';

import 'package:checklist/src/app.dart';
import 'package:checklist/src/data/app_preferences_repository.dart';
import 'package:checklist/src/data/checklist_repository.dart';
import 'package:checklist/src/data/starter_checklists.dart';
import 'package:checklist/src/models/checklist.dart';
import 'package:checklist/src/models/checklist_item.dart';
import 'package:checklist/src/models/onboarding_progress.dart';
import 'package:checklist/src/models/checklist_run.dart';
import 'package:checklist/src/screens/edit_screen.dart';
import 'package:checklist/src/screens/library_screen.dart';
import 'package:checklist/src/screens/run_screen.dart';
import 'package:checklist/src/shake_reset_controller.dart';
import 'package:checklist/src/state/app_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('tapping a checklist row toggles completion animation state', (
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
    final state = AppState.initialForTesting([checklist]);

    await tester.pumpWidget(
      ChecklistApp(
        appState: state,
        home: const RunScreen(checklistId: 'leave-home'),
      ),
    );

    expect(
      find.byKey(const ValueKey<String>('run-start-over-button')),
      findsNothing,
    );
    expect(
      tester
          .widget<Checkbox>(
            find.byKey(const ValueKey<String>('checklist-item-checkbox-keys')),
          )
          .value,
      isFalse,
    );
    expect(
      tester
          .widget<Align>(
            find.byKey(const ValueKey<String>('checklist-item-strike-keys')),
          )
          .widthFactor,
      0,
    );

    await tester.tap(
      find.byKey(const ValueKey<String>('checklist-item-row-keys')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    expect(find.text('View record'), findsOneWidget);
    expect(
      tester
          .widget<Checkbox>(
            find.byKey(const ValueKey<String>('checklist-item-checkbox-keys')),
          )
          .value,
      isTrue,
    );
    expect(
      tester
          .widget<Align>(
            find.byKey(const ValueKey<String>('checklist-item-strike-keys')),
          )
          .widthFactor,
      1,
    );
  });

  testWidgets('shows a single edit action in the run screen top bar', (
    tester,
  ) async {
    final checklist = Checklist(
      id: 'send-email',
      title: 'Send Email',
      actionLabel: 'send email',
      items: const [ChecklistItem(id: 'recipient', label: 'Recipient')],
      run: ChecklistRun(
        checkedItemIds: const <String>{},
        updatedAt: DateTime(2026, 3, 16),
      ),
    );
    final state = AppState.initialForTesting([checklist]);

    await tester.pumpWidget(
      ChecklistApp(
        appState: state,
        home: const RunScreen(checklistId: 'send-email'),
      ),
    );

    expect(find.byType(PopupMenuButton<Object?>), findsNothing);
    expect(find.byIcon(Icons.more_horiz), findsNothing);
    expect(find.byIcon(Icons.history_rounded), findsOneWidget);
    expect(find.byIcon(Icons.edit_outlined), findsOneWidget);
    expect(find.text('Share'), findsNothing);

    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();

    expect(find.byType(EditScreen), findsOneWidget);
  });

  testWidgets('shows completion dates newest first in the history sheet', (
    tester,
  ) async {
    final checklist = Checklist(
      id: 'send-email',
      title: 'Send Email',
      actionLabel: 'send email',
      items: const [ChecklistItem(id: 'recipient', label: 'Recipient')],
      run: ChecklistRun(
        checkedItemIds: {'recipient'},
        updatedAt: DateTime(2026, 7, 19, 14, 30),
        completedAt: DateTime(2026, 7, 19, 14, 30),
      ),
      completionHistory: [
        DateTime(2026, 7, 18, 9),
        DateTime(2026, 7, 19, 14, 30),
      ],
    );

    await tester.pumpWidget(
      ChecklistApp(
        appState: AppState.initialForTesting([checklist]),
        home: const RunScreen(checklistId: 'send-email'),
      ),
    );

    await tester.tap(
      find.byKey(const ValueKey<String>('completion-history-button')),
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey<String>('completion-history-sheet')),
      findsOneWidget,
    );
    expect(find.text('Completed 2 times'), findsOneWidget);
    expect(
      find.byKey(const ValueKey<String>('completion-history-item-0')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey<String>('completion-history-item-1')),
      findsOneWidget,
    );
    final newestItem = tester.widget<ListTile>(
      find.byKey(const ValueKey<String>('completion-history-item-0')),
    );
    final olderItem = tester.widget<ListTile>(
      find.byKey(const ValueKey<String>('completion-history-item-1')),
    );
    expect((newestItem.title! as Text).data, contains('July 19'));
    expect((olderItem.title! as Text).data, contains('July 18'));
    expect(
      tester
          .getTopLeft(
            find.byKey(const ValueKey<String>('completion-history-item-0')),
          )
          .dy,
      lessThan(
        tester
            .getTopLeft(
              find.byKey(const ValueKey<String>('completion-history-item-1')),
            )
            .dy,
      ),
    );
  });

  testWidgets(
    'shows an inline reset action after items are checked and starts over after confirmation',
    (tester) async {
      final checklist = Checklist(
        id: 'send-email',
        title: 'Send Email',
        actionLabel: 'send email',
        items: const [
          ChecklistItem(id: 'recipient', label: 'Recipient'),
          ChecklistItem(id: 'subject', label: 'Subject'),
        ],
        run: ChecklistRun(
          checkedItemIds: {'recipient', 'subject'},
          updatedAt: DateTime(2026, 3, 16),
        ),
      );
      final state = AppState.initialForTesting([checklist]);

      await tester.pumpWidget(
        ChecklistApp(
          appState: state,
          home: const RunScreen(checklistId: 'send-email'),
        ),
      );

      final readyVerdict = tester.widget<Text>(
        find.byKey(const ValueKey<String>('run-verdict')),
      );
      final readySpan = readyVerdict.textSpan! as TextSpan;
      final readySpans = readySpan.children!;
      final readyLead = readySpans.first as TextSpan;

      expect(readyVerdict.textAlign, TextAlign.start);
      expect(readyVerdict.textSpan!.toPlainText(), 'Ready to send email');
      expect(readyLead.text, 'Ready');
      expect(readyLead.style?.fontStyle, isNot(FontStyle.italic));
      expect(readyLead.style?.fontWeight, FontWeight.w700);
      final readyTail = readySpans.last as TextSpan;
      expect(readyTail.text, ' to send email');
      expect(readyTail.style?.fontWeight, isNot(FontWeight.w700));
      expect(find.text('2 of 2 checked'), findsNothing);
      expect(
        find.text('All set. You can move on or start over for a fresh pass.'),
        findsNothing,
      );
      expect(
        find.text('Finish every item to turn this routine green.'),
        findsNothing,
      );
      expect(find.text('Done for now'), findsNothing);
      expect(find.text('Start over'), findsNothing);
      expect(
        find.byKey(const ValueKey<String>('run-start-over-button')),
        findsOneWidget,
      );
      final verdictRow = tester.getRect(
        find.byKey(const ValueKey<String>('run-verdict-row')),
      );
      final startOverButton = tester.getRect(
        find.byKey(const ValueKey<String>('run-start-over-button')),
      );
      expect(startOverButton.right, closeTo(verdictRow.right, 0.01));
      expect(startOverButton.center.dy, closeTo(verdictRow.center.dy, 0.01));

      final fade = tester.widget<DecoratedBox>(
        find.byKey(const ValueKey<String>('run-verdict-fade')),
      );
      expect(
        (fade.decoration as BoxDecoration).gradient,
        isA<LinearGradient>(),
      );

      await tester.tap(
        find.byKey(const ValueKey<String>('run-start-over-button')),
      );
      await tester.pumpAndSettle();

      expect(find.text('Start over this checklist?'), findsOneWidget);
      expect(find.text('Cancel'), findsOneWidget);
      expect(find.text('Start over'), findsOneWidget);

      await tester.tap(find.text('Start over'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 120));

      await tester.pump(const Duration(milliseconds: 550));

      final notReadyVerdict = tester.widget<Text>(
        find.byKey(const ValueKey<String>('run-verdict')),
      );
      final notReadySpan = notReadyVerdict.textSpan! as TextSpan;
      final notReadySpans = notReadySpan.children!;
      final notReadyLead = notReadySpans.first as TextSpan;

      expect(
        notReadyVerdict.textSpan!.toPlainText(),
        'Not ready to send email',
      );
      expect(notReadyLead.text, 'Not ready');
      expect(notReadyLead.style?.fontStyle, isNot(FontStyle.italic));
      expect(notReadyLead.style?.fontWeight, FontWeight.w700);
      final notReadyTail = notReadySpans.last as TextSpan;
      expect(notReadyTail.text, ' to send email');
      expect(notReadyTail.style?.fontWeight, isNot(FontWeight.w700));
      expect(find.text('0 of 2 checked'), findsNothing);
      expect(
        find.byKey(const ValueKey<String>('run-start-over-button')),
        findsNothing,
      );
      // Only an interrupted run needs an undo. A finished one has a record.
      await tester.tap(find.text('Recipient'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('run-start-over-button')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Start over'));
      await tester.pumpAndSettle();
      expect(find.text('Undo'), findsOneWidget);
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('run-start-over-button')),
        findsOneWidget,
      );
    },
  );

  testWidgets('opens the same confirmation sheet when a shake event arrives', (
    tester,
  ) async {
    final checklist = Checklist(
      id: 'leave-home',
      title: 'Leave Home',
      actionLabel: 'leave home',
      items: const [ChecklistItem(id: 'keys', label: 'Keys')],
      run: ChecklistRun(
        checkedItemIds: {'keys'},
        updatedAt: DateTime(2026, 3, 16),
      ),
    );
    final state = AppState.initialForTesting([checklist]);
    final controller = StreamController<void>();
    addTearDown(controller.close);

    await tester.pumpWidget(
      ChecklistApp(
        appState: state,
        home: RunScreen(
          checklistId: 'leave-home',
          hiddenResetMode: HiddenResetMode.shake,
          shakeResetEvents: controller.stream,
        ),
      ),
    );

    controller.add(null);
    await tester.pumpAndSettle();

    expect(find.text('Start over this checklist?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(state.checklistById('leave-home').run.checkedItemIds, {'keys'});
  });

  testWidgets(
    'uses long press on the verdict area as the hidden reset fallback',
    (tester) async {
      final checklist = Checklist(
        id: 'send-document',
        title: 'Send Document',
        actionLabel: 'send document',
        items: const [
          ChecklistItem(id: 'filename', label: 'Correct file name'),
        ],
        run: ChecklistRun(
          checkedItemIds: {'filename'},
          updatedAt: DateTime(2026, 3, 16),
        ),
      );
      final state = AppState.initialForTesting([checklist]);

      await tester.pumpWidget(
        ChecklistApp(
          appState: state,
          home: const RunScreen(
            checklistId: 'send-document',
            hiddenResetMode: HiddenResetMode.longPress,
          ),
        ),
      );

      await tester.longPress(
        find.byKey(const ValueKey<String>('run-hidden-reset-area')),
      );
      await tester.pumpAndSettle();

      expect(find.text('Start over this checklist?'), findsOneWidget);
      await tester.tap(find.text('Start over'));
      await tester.pumpAndSettle();

      expect(state.checklistById('send-document').run.checkedItemIds, isEmpty);
    },
  );

  testWidgets('hides the edit action during onboarding', (tester) async {
    final checklist = starterChecklists().first;
    final state = AppState.initialForTesting(
      starterChecklists(),
      onboardingProgress: const OnboardingProgress(
        hasSeenOnboarding: false,
        step: OnboardingStep.checkFirstItem,
        hasShownLibraryPrompt: false,
      ),
    );

    await tester.pumpWidget(
      ChecklistApp(
        appState: state,
        home: RunScreen(checklistId: checklist.id),
      ),
    );

    expect(find.byIcon(Icons.edit_outlined), findsNothing);
    expect(find.byIcon(Icons.more_horiz), findsNothing);
  });

  testWidgets('starts over immediately during the onboarding reset step', (
    tester,
  ) async {
    final readyChecklist = starterChecklists().first.copyWith(
      run: ChecklistRun(
        checkedItemIds: {
          'leave-home-item-0',
          'leave-home-item-1',
          'leave-home-item-2',
          'leave-home-item-3',
        },
        updatedAt: DateTime(2026, 3, 17),
      ),
    );
    final state = AppState.initialForTesting(
      [readyChecklist, ...starterChecklists().skip(1)],
      onboardingProgress: const OnboardingProgress(
        hasSeenOnboarding: false,
        step: OnboardingStep.resetChecklist,
        hasShownLibraryPrompt: false,
      ),
    );

    await tester.pumpWidget(
      ChecklistApp(
        appState: state,
        home: RunScreen(
          checklistId: readyChecklist.id,
          hiddenResetMode: HiddenResetMode.shake,
          shakeResetEvents: Stream<void>.empty(),
        ),
      ),
    );

    await tester.tap(
      find.byKey(const ValueKey<String>('run-start-over-button')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 650));

    expect(find.text('Start over this checklist?'), findsNothing);
    expect(state.checklistById(readyChecklist.id).run.checkedItemIds, isEmpty);
  });

  testWidgets('repeated onboarding reset triggers only run one reset flow', (
    tester,
  ) async {
    final readyChecklist = starterChecklists().first.copyWith(
      run: ChecklistRun(
        checkedItemIds: {
          'leave-home-item-0',
          'leave-home-item-1',
          'leave-home-item-2',
          'leave-home-item-3',
        },
        updatedAt: DateTime(2026, 3, 17),
      ),
    );
    final state = TrackingAppState(
      checklists: [readyChecklist, ...starterChecklists().skip(1)],
      onboardingProgress: const OnboardingProgress(
        hasSeenOnboarding: false,
        step: OnboardingStep.resetChecklist,
        hasShownLibraryPrompt: false,
      ),
      startOverGate: Completer<void>(),
    );
    final controller = StreamController<void>();
    addTearDown(controller.close);

    await tester.pumpWidget(
      ChecklistApp(
        appState: state,
        home: _PushOnboardingRunOnMount(
          checklistId: readyChecklist.id,
          child: RunScreen(
            checklistId: readyChecklist.id,
            hiddenResetMode: HiddenResetMode.shake,
            shakeResetEvents: controller.stream,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    controller.add(null);
    controller.add(null);
    await tester.pump();
    state.startOverGate!.complete();
    await tester.pumpAndSettle();

    expect(state.startOverCalls, 1);
    expect(find.byType(RunScreen), findsNothing);
    expect(find.byType(LibraryScreen), findsOneWidget);
  });
}

class _PushOnboardingRunOnMount extends StatefulWidget {
  const _PushOnboardingRunOnMount({
    required this.checklistId,
    required this.child,
  });

  final String checklistId;
  final Widget child;

  @override
  State<_PushOnboardingRunOnMount> createState() =>
      _PushOnboardingRunOnMountState();
}

class _PushOnboardingRunOnMountState extends State<_PushOnboardingRunOnMount> {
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

      Navigator.of(
        context,
      ).push(MaterialPageRoute<void>(builder: (_) => widget.child));
    });
  }

  @override
  Widget build(BuildContext context) {
    return const LibraryScreen();
  }
}

class TrackingAppState extends AppState {
  TrackingAppState({
    required super.checklists,
    required super.onboardingProgress,
    this.startOverGate,
  }) : super(
         repository: ChecklistRepository.inMemory(checklists),
         preferencesRepository: AppPreferencesRepository.inMemory(
           onboardingProgress,
         ),
       );

  int startOverCalls = 0;
  final Completer<void>? startOverGate;

  @override
  Future<void> startOver(String checklistId) async {
    startOverCalls += 1;
    if (startOverGate != null) {
      await startOverGate!.future;
    }
    await super.startOver(checklistId);
  }
}
