import 'package:checklist/src/app.dart';
import 'package:checklist/src/data/starter_checklists.dart';
import 'package:checklist/src/models/app_settings.dart';
import 'package:checklist/src/models/onboarding_progress.dart';
import 'package:checklist/src/screens/edit_screen.dart';
import 'package:checklist/src/screens/library_screen.dart';
import 'package:checklist/src/screens/run_screen.dart';
import 'package:checklist/src/state/app_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'walks the iOS release smoke path from onboarding to share entry',
    (tester) async {
      final state = AppState.initialForTesting(
        starterChecklists(),
        onboardingProgress: OnboardingProgress.firstLaunch,
        hiddenResetMode: HiddenResetMode.longPress,
      );
      final semantics = tester.ensureSemantics();

      try {
        await tester.pumpWidget(ChecklistApp(appState: state));
        await tester.pumpAndSettle();

        expect(find.byType(LibraryScreen), findsOneWidget);
        expect(
          find.text(
            'Welcome to AllCheck. Tap Leave Home to try your first checklist.',
          ),
          findsOneWidget,
        );

        tester.semantics.tap(find.semantics.byLabel('Open Leave Home'));
        await tester.pumpAndSettle();

        expect(find.byType(RunScreen), findsOneWidget);

        tester.semantics.tap(find.semantics.byLabel('Check the first item'));
        await tester.pumpAndSettle();
        tester.semantics.tap(find.semantics.byLabel('Uncheck the first item'));
        await tester.pumpAndSettle();
        tester.semantics.tap(find.semantics.byLabel('Check the rest of the list'));
        await tester.pumpAndSettle();

        expect(find.text('Continue'), findsOneWidget);
        await tester.tap(find.text('Continue'));
        await tester.pumpAndSettle();

        tester.semantics.tap(find.semantics.byLabel('Start Over'));
        await tester.pumpAndSettle();

        expect(find.byType(LibraryScreen), findsOneWidget);
        expect(find.byKey(EditScreen.titleFieldKey), findsNothing);

        tester.semantics.tap(find.semantics.byLabel('Create your own checklist'));
        await tester.pumpAndSettle();

        expect(find.byType(EditScreen), findsOneWidget);
        await tester.pump(const Duration(milliseconds: 2500));
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey<String>('onboarding-overlay')),
          findsNothing,
        );

        await tester.enterText(
          find.byKey(EditScreen.titleFieldKey),
          'Flight Check',
        );
        await tester.enterText(
          find.byKey(EditScreen.actionFieldKey),
          'board flight',
        );
        await tester.enterText(
          find.byKey(const ValueKey<String>('item-field-0')),
          'Passport',
        );
        final saveButton = find.text('Save');
        await tester.ensureVisible(saveButton);
        await tester.tap(saveButton);
        await tester.pumpAndSettle();

        expect(find.byType(LibraryScreen), findsOneWidget);
        expect(find.text('Flight Check'), findsOneWidget);

        await tester.tap(find.text('Flight Check'));
        await tester.pumpAndSettle();

        expect(find.byType(RunScreen), findsOneWidget);
        await tester.tap(find.text('Passport'));
        await tester.pumpAndSettle();

        await tester.tap(find.byIcon(Icons.more_horiz));
        await tester.pumpAndSettle();
        expect(find.text('Share'), findsOneWidget);
        await tester.tapAt(const Offset(20, 120));
        await tester.pumpAndSettle();

        await tester.tap(
          find.byKey(const ValueKey<String>('run-start-over-button')),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Start over'));
        await tester.pumpAndSettle();

        expect(
          tester.widget<Checkbox>(find.byType(Checkbox)).value,
          isFalse,
        );
      } finally {
        semantics.dispose();
      }
    },
  );
}
