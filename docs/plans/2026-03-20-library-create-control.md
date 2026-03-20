# Library Create Control Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Replace the library screen's floating action button with a same-size ghost circular plus control that keeps the screen cleaner without changing placement or behavior.

**Architecture:** Keep using `Scaffold.floatingActionButton` and `FloatingActionButtonLocation.centerFloat` so the position stays unchanged, but swap the widget itself to a styled outlined circular button. Update the existing widget tests first so they stop depending on `FloatingActionButton` and instead verify the new control's presence, disabled state, and center position.

**Tech Stack:** Flutter, Dart widget tests

---

### Task 1: Update library create-control tests

**Files:**
- Modify: `test/screens/library_screen_test.dart`
- Modify: `test/widget_test.dart`

**Step 1: Write the failing test**

Change the library-screen expectations so they require a non-FAB create control, still keyed with `OnboardingKeys.libraryCreateButton`, and still centered at the bottom.

**Step 2: Run test to verify it fails**

Run: `./flutterw test test/screens/library_screen_test.dart test/widget_test.dart`

Expected: FAIL because the screen still renders `FloatingActionButton`.

### Task 2: Implement the ghost circular create control

**Files:**
- Modify: `lib/src/screens/library_screen.dart`

**Step 1: Write minimal implementation**

Replace the built-in floating action button with a custom circular outlined button that uses a grey border, grey plus icon, no raised fill, and the same onboarding key.

**Step 2: Preserve behavior**

Keep the create action, onboarding enabled/disabled logic, bottom-center placement, and accessibility meaning unchanged.

### Task 3: Verify the focused suite

**Files:**
- Test: `test/screens/library_screen_test.dart`
- Test: `test/widget_test.dart`

**Step 1: Run focused tests**

Run: `./flutterw test test/screens/library_screen_test.dart test/widget_test.dart`

Expected: PASS

**Step 2: Run focused analysis**

Run: `./flutterw analyze lib/src/screens/library_screen.dart test/screens/library_screen_test.dart test/widget_test.dart`

Expected: PASS with no issues
