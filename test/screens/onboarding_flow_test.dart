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
        "Welcome. Let's walk through one example so you can see how this works.",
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
    expect(find.text('Check the rest of the list.'), findsOneWidget);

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
    expect(
      find.text("Nice. When everything is checked, you're Ready to Go!"),
      findsOneWidget,
    );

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
    await tester.pumpAndSettle();

    expect(find.byType(RunScreen), findsNothing);
    expect(
      find.text("When you're ready, create one of your own."),
      findsOneWidget,
    );

    await tester.tap(find.byKey(OnboardingKeys.libraryCreateButton));
    await tester.pumpAndSettle();

    expect(find.byType(EditScreen), findsOneWidget);
    expect(
      find.byKey(const ValueKey<String>('onboarding-overlay')),
      findsNothing,
    );
  });
}
