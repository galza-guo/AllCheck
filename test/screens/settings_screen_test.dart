import 'package:checklist/src/about/app_metadata.dart';
import 'package:checklist/src/app.dart';
import 'package:checklist/src/data/starter_checklists.dart';
import 'package:checklist/src/models/app_settings.dart';
import 'package:checklist/src/models/checklist.dart';
import 'package:checklist/src/models/checklist_item.dart';
import 'package:checklist/src/models/checklist_run.dart';
import 'package:checklist/src/models/onboarding_progress.dart';
import 'package:checklist/src/screens/library_screen.dart';
import 'package:checklist/src/screens/run_screen.dart';
import 'package:checklist/src/screens/settings_screen.dart';
import 'package:checklist/src/state/app_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows the settings action only after onboarding is complete', (
    tester,
  ) async {
    await tester.pumpWidget(
      ChecklistApp(
        appState: AppState.initialForTesting(
          starterChecklists(),
          onboardingProgress: OnboardingProgress.firstLaunch,
        ),
      ),
    );

    expect(find.byIcon(Icons.settings_outlined), findsNothing);

    await tester.pumpWidget(
      ChecklistApp(
        appState: AppState.initialForTesting(starterChecklists()),
      ),
    );

    expect(find.byIcon(Icons.settings_outlined), findsOneWidget);
  });

  testWidgets('renders preferences, onboarding, and about sections', (
    tester,
  ) async {
    await tester.pumpWidget(
      ChecklistApp(
        appState: AppState.initialForTesting(starterChecklists()),
        appMetadataProvider: const FakeAppMetadataProvider(
          AppMetadata(version: '1.2.3', buildNumber: '4'),
        ),
      ),
    );

    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();

    expect(find.byType(SettingsScreen), findsOneWidget);
    expect(find.text('Preferences'), findsOneWidget);
    expect(find.text('Onboarding'), findsOneWidget);
    expect(find.text('About'), findsOneWidget);
    expect(find.text('Language'), findsOneWidget);
    expect(find.text('Reset behavior'), findsOneWidget);
    expect(find.text('Replay onboarding'), findsOneWidget);
    expect(find.text('Version'), findsOneWidget);
    expect(find.text('1.2.3 (4)'), findsOneWidget);
  });

  testWidgets('shows privacy policy and support destinations in settings', (
    tester,
  ) async {
    await tester.pumpWidget(
      ChecklistApp(
        appState: AppState.initialForTesting(starterChecklists()),
        appMetadataProvider: const FakeAppMetadataProvider(
          AppMetadata(version: '1.2.3', buildNumber: '4'),
        ),
      ),
    );

    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();

    final privacyRowFinder = find.byKey(
      const ValueKey<String>('settings-privacy-row'),
    );
    await tester.ensureVisible(privacyRowFinder);
    await tester.pumpAndSettle();

    expect(privacyRowFinder, findsOneWidget);
    expect(find.byKey(const ValueKey<String>('settings-support-row')), findsOneWidget);
    expect(find.text('Privacy Policy'), findsOneWidget);
    expect(find.text('Support'), findsOneWidget);
  });

  testWidgets('opens privacy policy and support details from settings', (
    tester,
  ) async {
    await tester.pumpWidget(
      ChecklistApp(
        appState: AppState.initialForTesting(starterChecklists()),
        appMetadataProvider: const FakeAppMetadataProvider(
          AppMetadata(version: '1.2.3', buildNumber: '4'),
        ),
      ),
    );

    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();

    final privacyRowFinder = find.byKey(
      const ValueKey<String>('settings-privacy-row'),
    );
    await tester.ensureVisible(privacyRowFinder);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Privacy Policy').last);
    await tester.pumpAndSettle();

    expect(find.text('Privacy Policy'), findsWidgets);
    expect(
      find.text('All checklist data is stored only on this device.'),
      findsOneWidget,
    );

    Navigator.of(tester.element(find.text('Privacy Policy').last)).pop();
    await tester.pumpAndSettle();

    final supportRowFinder = find.byKey(
      const ValueKey<String>('settings-support-row'),
    );
    await tester.ensureVisible(supportRowFinder);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Support').last);
    await tester.pumpAndSettle();

    expect(find.text('Support'), findsWidgets);
    expect(
      find.text(
        'If something feels wrong, include your app version and what you were doing.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('changing language updates visible strings immediately', (
    tester,
  ) async {
    await tester.pumpWidget(
      ChecklistApp(
        appState: AppState.initialForTesting(starterChecklists()),
        appMetadataProvider: const FakeAppMetadataProvider(
          AppMetadata(version: '1.0.0', buildNumber: '1'),
        ),
      ),
    );

    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('settings-language-row')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('中文').last);
    await tester.pumpAndSettle();

    expect(find.text('设置'), findsOneWidget);

    Navigator.of(
      tester.element(find.byType(SettingsScreen)),
    ).pop();
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey<String>('app-bar-logo')), findsOneWidget);
  });

  testWidgets('changing reset behavior applies to newly opened checklist runs', (
    tester,
  ) async {
    final state = AppState.initialForTesting([
      Checklist(
        id: 'leave-home',
        title: 'Leave Home',
        actionLabel: 'leave home',
        items: const [ChecklistItem(id: 'keys', label: 'Keys')],
        run: ChecklistRun(
          checkedItemIds: const <String>{},
          updatedAt: DateTime(2026, 3, 18),
        ),
      ),
    ]);

    await tester.pumpWidget(
      ChecklistApp(
        appState: state,
        appMetadataProvider: const FakeAppMetadataProvider(
          AppMetadata(version: '1.0.0', buildNumber: '1'),
        ),
      ),
    );

    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('settings-reset-row')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Long press'));
    await tester.pumpAndSettle();

    Navigator.of(
      tester.element(find.byType(SettingsScreen)),
    ).pop();
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey<String>('library-row-leave-home')));
    await tester.pumpAndSettle();

    expect(
      tester.widget<RunScreen>(find.byType(RunScreen)).hiddenResetMode,
      HiddenResetMode.longPress,
    );
  });

  testWidgets('replay onboarding closes settings and restarts on the library', (
    tester,
  ) async {
    final state = AppState.initialForTesting(starterChecklists());

    await tester.pumpWidget(
      ChecklistApp(
        appState: state,
        appMetadataProvider: const FakeAppMetadataProvider(
          AppMetadata(version: '1.0.0', buildNumber: '1'),
        ),
      ),
    );

    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('settings-replay-row')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Replay'));
    await tester.pumpAndSettle();

    expect(find.byType(SettingsScreen), findsNothing);
    expect(find.byType(LibraryScreen), findsOneWidget);
    expect(
      find.byKey(const ValueKey<String>('onboarding-overlay')),
      findsOneWidget,
    );
    expect(state.isOnboardingActive, isTrue);
  });
}

class FakeAppMetadataProvider implements AppMetadataProvider {
  const FakeAppMetadataProvider(this.metadata);

  final AppMetadata metadata;

  @override
  Future<AppMetadata> load() async => metadata;
}
