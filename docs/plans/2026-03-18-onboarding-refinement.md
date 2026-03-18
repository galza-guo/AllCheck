# Checklist Onboarding Refinement Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Refine the existing first-launch onboarding so the first action is clearer, message boxes stay near their targets, the ready/reset return moments feel intentional, the final highlight is correct, and the onboarding ends with an automatic editor completion step.

**Architecture:** Keep the current onboarding route and state machine as the base, then extend it with a short return-to-library confirmation step and a final editor completion step. Rework the overlay to support target-aware message placement and timed fade-out behavior, while wiring the library, run, and edit screens to expose the new targets and transitions cleanly.

**Tech Stack:** Flutter, Dart, Material 3, existing localization system (`gen-l10n`), existing app state and onboarding overlay, existing widget tests with `flutter_test`

---

### Task 1: Extend the onboarding state machine for the revised ending flow

**Files:**
- Modify: `lib/src/models/onboarding_progress.dart`
- Modify: `lib/src/state/app_state.dart`
- Modify: `test/state/app_state_test.dart`

**Step 1: Write the failing state tests**

Add focused tests for:

- the post-reset flow distinguishes a short library-return confirmation from the later create step
- opening the editor from onboarding moves into a final completion step instead of immediately marking onboarding complete
- auto-completing that final editor step marks onboarding complete

Run:

```bash
./flutterw test test/state/app_state_test.dart
```

Expected: FAIL because the current onboarding model stops at the library create step and does not represent the new return/editor completion moments.

**Step 2: Implement the minimal state changes**

Update the onboarding step model and `AppState` transitions so the flow can represent:

- return-to-library confirmation
- create-your-own prompt
- final editor completion

Keep the gating logic centralized in `AppState`.

**Step 3: Re-run the focused state tests**

Run:

```bash
./flutterw test test/state/app_state_test.dart
```

Expected: PASS

**Step 4: Commit**

```bash
git add lib/src/models/onboarding_progress.dart lib/src/state/app_state.dart test/state/app_state_test.dart
git commit -m "feat: refine onboarding completion states"
```

### Task 2: Rework overlay copy, placement, and timed transitions

**Files:**
- Modify: `lib/src/widgets/onboarding_overlay.dart`
- Modify: `lib/l10n/app_en.arb`
- Modify: `lib/l10n/app_zh.arb`
- Modify: generated localization files under `lib/l10n`
- Modify: `test/widget_test.dart`

**Step 1: Write the failing overlay/widget tests**

Add tests that cover:

- updated welcome copy (`Tap Leave Home.`)
- updated ready-state copy (`You're ready to leave home.`)
- target-aware message placement choosing a nearby position for a highlighted target
- automatic advancement from the short library-return confirmation
- automatic fade-out from the final editor completion step

Run:

```bash
./flutterw test test/widget_test.dart
```

Expected: FAIL because the current overlay still uses the older copy, older placement heuristics, and no timed final dismissal.

**Step 2: Implement the minimal overlay and localization changes**

Update the overlay to:

- read the revised strings from localization
- anchor the message box near its current target whenever possible
- support the short return confirmation step
- support the final timed fade-out step in the editor

Add the revised onboarding strings and regenerate localization output.

Run:

```bash
./flutterw gen-l10n
```

**Step 3: Re-run the focused overlay tests**

Run:

```bash
./flutterw test test/widget_test.dart
```

Expected: PASS

**Step 4: Commit**

```bash
git add lib/src/widgets/onboarding_overlay.dart lib/l10n/app_en.arb lib/l10n/app_zh.arb lib/l10n test/widget_test.dart
git commit -m "feat: refine onboarding copy and overlay placement"
```

### Task 3: Wire the revised flow into library, run, and edit screens

**Files:**
- Modify: `lib/src/screens/library_screen.dart`
- Modify: `lib/src/screens/run_screen.dart`
- Modify: `lib/src/screens/edit_screen.dart`
- Modify: `lib/src/onboarding/onboarding_keys.dart`
- Modify: `test/screens/library_screen_test.dart`
- Modify: `test/screens/run_screen_test.dart`
- Modify: `test/screens/edit_screen_test.dart`
- Modify: `test/screens/onboarding_flow_test.dart`

**Step 1: Write the failing integrated flow tests**

Add or update tests for:

- the welcome step clearly targeting `Leave Home`
- the ready message appearing near the verdict after all sample items are checked
- reset returning through a short library confirmation instead of an abrupt snap
- the `+` spotlight landing on the actual centered floating action button
- the final editor step highlighting the title row
- the final overlay disappearing automatically after a short delay without another user tap

Run:

```bash
./flutterw test test/screens/onboarding_flow_test.dart
./flutterw test test/screens/library_screen_test.dart
./flutterw test test/screens/run_screen_test.dart
./flutterw test test/screens/edit_screen_test.dart
```

Expected: FAIL because the current flow still ends at the library create step, uses the older target placement, and requires the old final interaction pattern.

**Step 2: Implement the minimal screen wiring**

Update the screens to:

- expose the correct final editor title-row target
- preserve the visible return to the library after reset
- hand off correctly from return confirmation to create prompt
- complete onboarding automatically after the editor finish step

Make sure the final `+` spotlight uses the actual button center, not a misaligned wrapper position.

**Step 3: Re-run the focused screen tests**

Run:

```bash
./flutterw test test/screens/onboarding_flow_test.dart
./flutterw test test/screens/library_screen_test.dart
./flutterw test test/screens/run_screen_test.dart
./flutterw test test/screens/edit_screen_test.dart
```

Expected: PASS

**Step 4: Commit**

```bash
git add lib/src/screens/library_screen.dart lib/src/screens/run_screen.dart lib/src/screens/edit_screen.dart lib/src/onboarding/onboarding_keys.dart test/screens/library_screen_test.dart test/screens/run_screen_test.dart test/screens/edit_screen_test.dart test/screens/onboarding_flow_test.dart
git commit -m "feat: refine onboarding transitions and final step"
```

### Task 4: Update the docs note and run full verification

**Files:**
- Modify: `README.md`

**Step 1: Add the short docs note**

Update `README.md` so it briefly mentions the first-launch guided example based on `Leave Home`.

**Step 2: Run full verification**

Run:

```bash
./flutterw analyze
./flutterw test
```

Expected: PASS

**Step 3: Commit**

```bash
git add README.md
git commit -m "docs: update onboarding note"
```
