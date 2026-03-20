import 'package:checklist/src/app.dart';
import 'package:checklist/src/data/starter_checklists.dart';
import 'package:checklist/src/models/onboarding_progress.dart';
import 'package:checklist/src/onboarding/onboarding_keys.dart';
import 'package:checklist/src/screens/edit_screen.dart';
import 'package:checklist/src/screens/run_screen.dart';
import 'package:checklist/src/state/app_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('walks through the first-launch onboarding flow', (tester) async {
    final state = AppState.initialForTesting(
      starterChecklists(),
      onboardingProgress: OnboardingProgress.firstLaunch,
    );

    await tester.pumpWidget(ChecklistApp(appState: state));

    expect(
      find.text(
        "Welcome to AllCheck. Tap Leave Home to try your first checklist.",
      ),
      findsOneWidget,
    );

    await tester.tap(
      find.byKey(const ValueKey<String>('library-row-leave-home')),
      warnIfMissed: false,
    );
    await tester.pumpAndSettle();

    expect(find.byType(RunScreen), findsOneWidget);

    await tester.tap(
      find.byKey(
        const ValueKey<String>('checklist-item-row-leave-home-item-0'),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.text('Changed your mind? Tap it again to uncheck it.'),
      findsOneWidget,
    );

    await tester.tap(
      find.byKey(
        const ValueKey<String>('checklist-item-row-leave-home-item-0'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Check all items.'), findsOneWidget);

    await tester.tap(
      find.byKey(
        const ValueKey<String>('checklist-item-row-leave-home-item-0'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(
        const ValueKey<String>('checklist-item-row-leave-home-item-1'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(
        const ValueKey<String>('checklist-item-row-leave-home-item-2'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(
        const ValueKey<String>('checklist-item-row-leave-home-item-3'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text("You're ready to leave home."), findsOneWidget);

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Want to begin again? Shake your phone or tap the Reset button to Start Over.',
      ),
      findsOneWidget,
    );

    await tester.tap(
      find.byKey(const ValueKey<String>('run-start-over-button')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));

    expect(find.byType(RunScreen), findsNothing);
    expect(find.text('Back to your checklists.'), findsOneWidget);
    expect(state.onboardingStep, OnboardingStep.backToLibrary);

    await tester.pump(const Duration(milliseconds: 950));

    expect(find.text('Now make your own.'), findsOneWidget);
    expect(state.onboardingStep, OnboardingStep.createChecklist);

    await tester.tap(find.byKey(OnboardingKeys.libraryCreateButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    expect(find.byType(EditScreen), findsOneWidget);
    expect(find.text("You're all set!"), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('onboarding-scrim')), findsNothing);

    await tester.pump(const Duration(milliseconds: 1800));

    expect(find.text("You're all set!"), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1200));
    await tester.pump();

    expect(
      find.byKey(const ValueKey<String>('onboarding-overlay')),
      findsNothing,
    );
    expect(state.isOnboardingActive, isFalse);
  });
}
