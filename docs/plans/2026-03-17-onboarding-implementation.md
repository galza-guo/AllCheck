# Checklist Onboarding Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Build a first-launch onboarding flow that walks users through the `Leave Home` starter checklist with spotlight overlays, locked interactions, a visible reset action, and local completion persistence.

**Architecture:** Keep onboarding progress separate from checklist data by introducing a small preferences repository backed by its own JSON file. Extend `AppState` to coordinate onboarding progress, expected user actions, and persistence, then render a reusable spotlight overlay from the app shell while the library and run screens expose specific spotlight targets and disable all other interactions during onboarding.

**Tech Stack:** Flutter, Dart, Material 3, existing `path_provider`, existing localization setup, existing widget tests with `flutter_test`, and an injected shake-detection adapter for mobile reset support

---

### Task 1: Persist onboarding progress separately from checklist data

**Files:**
- Create: `lib/src/models/onboarding_progress.dart`
- Create: `lib/src/data/app_preferences_repository.dart`
- Create: `test/data/app_preferences_repository_test.dart`

**Step 1: Write the failing repository test**

Create `test/data/app_preferences_repository_test.dart` with coverage for:

```dart
test('saves and reloads onboarding progress from disk', () async {
  final tempDir = await Directory.systemTemp.createTemp('app_prefs_test_');
  addTearDown(() => tempDir.delete(recursive: true));

  final repository = AppPreferencesRepository.forTesting(tempDir.path);
  const progress = OnboardingProgress(
    hasSeenOnboarding: false,
    step: OnboardingStep.uncheckFirstItem,
    hasShownLibraryPrompt: false,
  );

  await repository.saveOnboardingProgress(progress);
  final loaded = await repository.loadOnboardingProgress();

  expect(loaded, progress);
});
```

**Step 2: Run the test to verify failure**

Run:

```bash
./flutterw test test/data/app_preferences_repository_test.dart
```

Expected: FAIL because the onboarding model and repository do not exist yet.

**Step 3: Write the minimal persistence layer**

Create `lib/src/models/onboarding_progress.dart` with:

```dart
enum OnboardingStep {
  welcome,
  checkFirstItem,
  uncheckFirstItem,
  finishChecklist,
  readyState,
  resetChecklist,
  backToLibrary,
  complete,
}

class OnboardingProgress {
  const OnboardingProgress({
    required this.hasSeenOnboarding,
    required this.step,
    required this.hasShownLibraryPrompt,
  });

  final bool hasSeenOnboarding;
  final OnboardingStep step;
  final bool hasShownLibraryPrompt;
}
```

Create `lib/src/data/app_preferences_repository.dart` to read and write a dedicated JSON file such as `app_preferences.json`, and expose:

```dart
Future<OnboardingProgress> loadOnboardingProgress();
Future<void> saveOnboardingProgress(OnboardingProgress progress);
```

Use a default progress value of `welcome` when no preferences file exists.

**Step 4: Run the repository tests**

Run:

```bash
./flutterw test test/data/app_preferences_repository_test.dart
```

Expected: PASS

**Step 5: Commit**

```bash
git add lib/src/models/onboarding_progress.dart lib/src/data/app_preferences_repository.dart test/data/app_preferences_repository_test.dart
git commit -m "feat: persist onboarding progress"
```

### Task 2: Teach AppState how onboarding progresses

**Files:**
- Modify: `lib/src/state/app_state.dart`
- Modify: `test/state/app_state_test.dart`
- Modify: `lib/src/data/app_preferences_repository.dart`
- Modify: `lib/src/models/onboarding_progress.dart`

**Step 1: Write the failing AppState tests**

Extend `test/state/app_state_test.dart` with tests for:

```dart
test('bootstraps onboarding as active on first launch', () async {
  final state = await AppState.bootstrap(
    repository: ChecklistRepository.inMemory(),
    preferencesRepository: AppPreferencesRepository.inMemory(),
  );

  expect(state.isOnboardingActive, isTrue);
  expect(state.onboardingStep, OnboardingStep.welcome);
});

test('advances only when the expected onboarding action occurs', () async {
  final state = await AppState.bootstrap(
    repository: ChecklistRepository.inMemory(),
    preferencesRepository: AppPreferencesRepository.inMemory(),
  );

  await state.handleChecklistOpened('leave-home');
  expect(state.onboardingStep, OnboardingStep.checkFirstItem);

  await state.handleChecklistOpened('send-email');
  expect(state.onboardingStep, OnboardingStep.checkFirstItem);
});
```

Also add tests for:

- checking and unchecking the first item moves between the correct steps
- fully checking the `Leave Home` checklist exposes the ready step
- acknowledging the ready step moves to reset
- resetting the checklist moves back to the library prompt
- completing the library prompt sets `hasSeenOnboarding`

**Step 2: Run the state tests to verify failure**

Run:

```bash
./flutterw test test/state/app_state_test.dart
```

Expected: FAIL because onboarding APIs do not exist on `AppState`.

**Step 3: Implement onboarding state and transitions**

Update `lib/src/state/app_state.dart` to:

- accept an `AppPreferencesRepository`
- load `OnboardingProgress` during bootstrap
- expose:

```dart
bool get isOnboardingActive;
OnboardingStep get onboardingStep;
bool onboardingAllowsChecklistOpen(String checklistId);
bool onboardingAllowsItemTap(String checklistId, String itemId);
bool get onboardingAllowsReset;
bool get onboardingShowsLibraryFab;
Future<void> handleChecklistOpened(String checklistId);
Future<void> handleReadyStepAcknowledged();
Future<void> handleOnboardingCompleted();
```

- advance only on expected actions
- persist progress after every onboarding transition

Keep all onboarding rules inside `AppState` so the screens stay thin and declarative.

**Step 4: Run the updated state tests**

Run:

```bash
./flutterw test test/state/app_state_test.dart
```

Expected: PASS

**Step 5: Commit**

```bash
git add lib/src/state/app_state.dart lib/src/data/app_preferences_repository.dart lib/src/models/onboarding_progress.dart test/state/app_state_test.dart
git commit -m "feat: add onboarding state machine"
```

### Task 3: Build the reusable spotlight overlay

**Files:**
- Create: `lib/src/onboarding/onboarding_keys.dart`
- Create: `lib/src/widgets/onboarding_overlay.dart`
- Modify: `lib/src/app.dart`
- Modify: `test/widget_test.dart`

**Step 1: Write the failing widget test for the overlay host**

Replace or extend `test/widget_test.dart` with a focused app-shell test:

```dart
testWidgets('shows onboarding overlay on first launch', (tester) async {
  final state = await AppState.bootstrap(
    repository: ChecklistRepository.inMemory(),
    preferencesRepository: AppPreferencesRepository.inMemory(),
  );

  await tester.pumpWidget(ChecklistApp(appState: state));

  expect(find.text("Welcome. Let's walk through one example so you can see how this works."), findsOneWidget);
});
```

Also add an assertion that the overlay is rendered above the app shell when onboarding is active.

**Step 2: Run the widget test to verify failure**

Run:

```bash
./flutterw test test/widget_test.dart
```

Expected: FAIL because the app shell does not render onboarding UI yet.

**Step 3: Implement the overlay host**

Create `lib/src/onboarding/onboarding_keys.dart` with `GlobalKey` targets for:

- `libraryLeaveHomeRow`
- `libraryCreateButton`
- `runFirstItemRow`
- `runChecklistArea`
- `runVerdictBar`
- `runResetButton`

Create `lib/src/widgets/onboarding_overlay.dart` to:

- draw a dimmed scrim
- cut out a rounded spotlight around the current target
- render the current onboarding copy
- optionally render a single overlay continue button for the ready-state step

Update `lib/src/app.dart` to wrap the home content in a `Stack` via `MaterialApp.builder`:

```dart
builder: (context, child) {
  return Stack(
    children: [
      child!,
      if (appState.isOnboardingActive) OnboardingOverlay(state: appState),
    ],
  );
},
```

**Step 4: Run the widget test again**

Run:

```bash
./flutterw test test/widget_test.dart
```

Expected: PASS

**Step 5: Commit**

```bash
git add lib/src/onboarding/onboarding_keys.dart lib/src/widgets/onboarding_overlay.dart lib/src/app.dart test/widget_test.dart
git commit -m "feat: add onboarding spotlight overlay"
```

### Task 4: Integrate the library and run screens with gated onboarding actions

**Files:**
- Modify: `lib/src/screens/library_screen.dart`
- Modify: `lib/src/screens/run_screen.dart`
- Modify: `test/screens/library_screen_test.dart`
- Modify: `test/screens/run_screen_test.dart`
- Create: `test/screens/onboarding_flow_test.dart`
- Create: `lib/src/services/shake_reset_adapter.dart`

**Step 1: Write the failing flow test**

Create `test/screens/onboarding_flow_test.dart` with a full walkthrough:

```dart
testWidgets('walks the user through the Leave Home onboarding flow', (tester) async {
  final state = await AppState.bootstrap(
    repository: ChecklistRepository.inMemory(),
    preferencesRepository: AppPreferencesRepository.inMemory(),
  );

  await tester.pumpWidget(ChecklistApp(appState: state));

  await tester.tap(find.byKey(OnboardingKeys.libraryLeaveHomeRowKey));
  await tester.pumpAndSettle();

  await tester.tap(find.byKey(const ValueKey<String>('checklist-item-row-leave-home-item-0')));
  await tester.pumpAndSettle();

  await tester.tap(find.byKey(const ValueKey<String>('checklist-item-row-leave-home-item-0')));
  await tester.pumpAndSettle();

  // finish remaining items, acknowledge ready, reset, return to library
});
```

Also add assertions that:

- the overflow menu is disabled during onboarding
- non-target checklist rows do not respond early
- the library FAB is not actionable until the final step

**Step 2: Run the flow test to verify failure**

Run:

```bash
./flutterw test test/screens/onboarding_flow_test.dart
```

Expected: FAIL because the screens do not honor onboarding restrictions yet.

**Step 3: Implement screen-level gating and reset support**

Update `lib/src/screens/library_screen.dart` to:

- attach `OnboardingKeys.libraryLeaveHomeRow` to the `Leave Home` row
- attach `OnboardingKeys.libraryCreateButton` to the floating action button
- disable all row taps except the currently allowed onboarding target
- disable swipe actions and reordering during onboarding

Update `lib/src/screens/run_screen.dart` to:

- attach onboarding keys to the first row, checklist area, verdict bar, and reset control
- expose a visible reset button on-screen instead of relying only on the overflow menu
- disable the overflow menu during onboarding
- allow only the expected item taps at each step
- call the new `AppState` onboarding handlers after each relevant action
- use `shake_reset_adapter.dart` so mobile shake can trigger the same reset path as the button

Create `lib/src/services/shake_reset_adapter.dart` with a small injected interface so widget tests can supply a fake and non-mobile platforms can no-op safely.

**Step 4: Run the focused screen tests**

Run:

```bash
./flutterw test test/screens/library_screen_test.dart
./flutterw test test/screens/run_screen_test.dart
./flutterw test test/screens/onboarding_flow_test.dart
```

Expected: PASS

**Step 5: Commit**

```bash
git add lib/src/screens/library_screen.dart lib/src/screens/run_screen.dart lib/src/services/shake_reset_adapter.dart test/screens/library_screen_test.dart test/screens/run_screen_test.dart test/screens/onboarding_flow_test.dart
git commit -m "feat: wire guided onboarding into library and run screens"
```

### Task 5: Add localized copy and run final verification

**Files:**
- Modify: `lib/l10n/app_en.arb`
- Modify: `lib/l10n/app_zh.arb`
- Modify: generated localization files updated by Flutter
- Modify: `README.md`

**Step 1: Write a failing localization assertion**

Add a final assertion to `test/screens/onboarding_flow_test.dart` that the welcome copy and final library prompt are sourced from localization instead of hard-coded widget text.

Example:

```dart
expect(find.text("Welcome. Let's walk through one example so you can see how this works."), findsOneWidget);
expect(find.text("When you're ready, create one of your own."), findsOneWidget);
```

**Step 2: Run the flow test to verify failure**

Run:

```bash
./flutterw test test/screens/onboarding_flow_test.dart
```

Expected: FAIL if the strings are still hard-coded or missing from localization files.

**Step 3: Add the localized onboarding copy and docs note**

Update `lib/l10n/app_en.arb` and `lib/l10n/app_zh.arb` with strings for:

- welcome
- first check
- uncheck
- finish the list
- ready state
- reset instruction
- final library prompt
- ready-step continue button

Update `README.md` with one short note that the app includes a first-launch guided example based on the `Leave Home` starter checklist.

**Step 4: Run full verification**

Run:

```bash
./flutterw analyze
./flutterw test
```

Expected: PASS

Then manually verify on a mobile simulator and desktop target:

- first launch shows onboarding
- only the instructed target responds at each step
- shake-to-reset works on mobile and does nothing harmful on desktop
- completing onboarding suppresses future automatic runs

**Step 5: Commit**

```bash
git add README.md lib/l10n/app_en.arb lib/l10n/app_zh.arb lib/l10n test
git commit -m "feat: finalize localized onboarding flow"
```
