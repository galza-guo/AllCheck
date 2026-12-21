import 'package:checklist/src/about/app_metadata.dart';
import 'package:checklist/src/about/external_links.dart';
import 'package:checklist/src/about/more_projects_screen.dart';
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
      ChecklistApp(appState: AppState.initialForTesting(starterChecklists())),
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
    expect(find.text('Settings'), findsNothing);
    expect(
      find.byKey(const ValueKey<String>('settings-header')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey<String>('settings-header-icon')),
      findsOneWidget,
    );
    expect(
      tester
          .widget<Image>(
            find.byKey(const ValueKey<String>('settings-header-icon')),
          )
          .image,
      isA<AssetImage>().having(
        (image) => image.assetName,
        'assetName',
        'assets/branding/allset_wordmark.png',
      ),
    );
    final headerImageSize = tester.getSize(
      find.byKey(const ValueKey<String>('settings-header-icon')),
    );
    expect(headerImageSize.height, 76);
    expect(headerImageSize.width, greaterThan(180));
    expect(find.text('Preferences'), findsOneWidget);
    expect(find.text('Onboarding'), findsNothing);
    expect(find.text('About'), findsOneWidget);
    expect(find.text('Language'), findsOneWidget);
    expect(find.text('Reset behavior'), findsOneWidget);
    expect(find.text('Try the guided example'), findsOneWidget);
    expect(find.text('1.2.3 (4)'), findsOneWidget);
    expect(find.text('Version'), findsNothing);
    expect(
      find.text('Everything is stored locally on this device.'),
      findsNothing,
    );
    expect(
      find.text('Choose the app language or follow the system setting.'),
      findsNothing,
    );
    expect(
      find.text(
        'Automatic uses shake on supported phones and long press elsewhere.',
      ),
      findsNothing,
    );
    expect(
      find.text('Walk through the starter checklist again.'),
      findsNothing,
    );
    expect(
      find.text(
        'Local-first checklists for repeatable routines and ready-or-not decisions.',
      ),
      findsNothing,
    );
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
    expect(
      find.byKey(const ValueKey<String>('settings-support-row')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey<String>('settings-more-projects-row')),
      findsOneWidget,
    );
    expect(find.text('Privacy Policy'), findsOneWidget);
    expect(find.text('Support'), findsOneWidget);
    expect(find.text('More by Me'), findsOneWidget);
  });

  testWidgets('opens the bundled More by Me catalog from settings', (
    tester,
  ) async {
    await tester.pumpWidget(
      ChecklistApp(
        appState: AppState.initialForTesting(starterChecklists()),
        home: const SettingsScreen(
          appMetadataProvider: FakeAppMetadataProvider(
            AppMetadata(version: '1.2.3', buildNumber: '4'),
          ),
        ),
      ),
    );

    final moreProjectsRow = find.byKey(
      const ValueKey<String>('settings-more-projects-row'),
    );
    await tester.ensureVisible(moreProjectsRow);
    await tester.pumpAndSettle();
    await tester.tap(moreProjectsRow);
    await tester.pumpAndSettle();

    expect(find.byType(MoreProjectsScreen), findsOneWidget);
    expect(
      find.byKey(const ValueKey<String>('more-project-allcheck')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey<String>('more-project-pocket-senryu')),
      findsOneWidget,
    );
  });

  testWidgets('opens privacy policy and support details from settings', (
    tester,
  ) async {
    final openedUris = <Uri>[];

    await tester.pumpWidget(
      ChecklistApp(
        appState: AppState.initialForTesting(starterChecklists()),
        home: SettingsScreen(
          appMetadataProvider: const FakeAppMetadataProvider(
            AppMetadata(version: '1.2.3', buildNumber: '4'),
          ),
          linkOpener: (uri) async {
            openedUris.add(uri);
            return true;
          },
        ),
      ),
    );

    final privacyRowFinder = find.byKey(
      const ValueKey<String>('settings-privacy-row'),
    );
    await tester.ensureVisible(privacyRowFinder);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Privacy Policy').last);
    await tester.pumpAndSettle();

    expect(openedUris, contains(privacyPolicyUri));
    expect(find.byType(SettingsScreen), findsOneWidget);

    final supportRowFinder = find.byKey(
      const ValueKey<String>('settings-support-row'),
    );
    await tester.ensureVisible(supportRowFinder);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Support').last);
    await tester.pumpAndSettle();

    expect(openedUris, contains(supportUri));
  });

  testWidgets('changing language updates visible strings immediately', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    try {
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
      await tester.tap(
        find.byKey(const ValueKey<String>('settings-language-row')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('中文').last);
      await tester.pumpAndSettle();

      expect(find.text('偏好'), findsOneWidget);
      expect(
        find.byKey(const ValueKey<String>('settings-header-icon')),
        findsOneWidget,
      );

      Navigator.of(tester.element(find.byType(SettingsScreen))).pop();
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey<String>('app-bar-logo')),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel('妥妥单'), findsOneWidget);
    } finally {
      semantics.dispose();
    }
  });

  testWidgets(
    'changing reset behavior applies to newly opened checklist runs',
    (tester) async {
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
      await tester.tap(
        find.byKey(const ValueKey<String>('settings-reset-row')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Long press'));
      await tester.pumpAndSettle();

      Navigator.of(tester.element(find.byType(SettingsScreen))).pop();
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const ValueKey<String>('library-row-leave-home')),
      );
      await tester.pumpAndSettle();

      expect(
        tester.widget<RunScreen>(find.byType(RunScreen)).hiddenResetMode,
        HiddenResetMode.longPress,
      );
    },
  );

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
    final replayRowFinder = find.byKey(
      const ValueKey<String>('settings-replay-row'),
    );
    await tester.ensureVisible(replayRowFinder);
    await tester.pumpAndSettle();
    await tester.tap(replayRowFinder);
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

  testWidgets('stays on settings when link launch fails', (tester) async {
    final state = AppState.initialForTesting(starterChecklists());

    await tester.pumpWidget(
      ChecklistApp(
        appState: state,
        home: SettingsScreen(
          appMetadataProvider: const FakeAppMetadataProvider(
            AppMetadata(version: '1.2.3', buildNumber: '4'),
          ),
          linkOpener: (uri) async => false,
        ),
      ),
    );

    final privacyRowFinder = find.byKey(
      const ValueKey<String>('settings-privacy-row'),
    );
    await tester.ensureVisible(privacyRowFinder);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Privacy Policy').last);
    await tester.pumpAndSettle();

    expect(find.byType(SettingsScreen), findsOneWidget);
    expect(
      find.byKey(const ValueKey<String>('settings-privacy-row')),
      findsOneWidget,
    );
  });
}

class FakeAppMetadataProvider implements AppMetadataProvider {
  const FakeAppMetadataProvider(this.metadata);

  final AppMetadata metadata;

  @override
  Future<AppMetadata> load() async => metadata;
}
