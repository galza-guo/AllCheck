# Library Sparse Centering Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Center the library's checklist block when it fully fits on screen, while leaving checklist run screens top-aligned.

**Architecture:** Update the library screen to choose between a centered non-scrollable layout and the existing top-aligned scrollable layout based on viewport height. Cover the new behavior with a widget test that proves a short library list sits lower than the normal top padding when it fits on one screen.

**Tech Stack:** Flutter, Dart widget tests

---

### Task 1: Add a failing sparse-library layout test

**Files:**
- Modify: `test/screens/library_screen_test.dart`

**Step 1: Write the failing test**

Add a widget test that pumps a short completed-onboarding library, measures the top of the first checklist row, and expects it to be meaningfully lower than the current fixed top padding.

**Step 2: Run test to verify it fails**

Run: `flutter test test/screens/library_screen_test.dart --plain-name "centers a short library list when it fits on one screen"`

Expected: FAIL because the library still uses a top-aligned list with `12` points of top padding.

### Task 2: Implement centered sparse-library layout

**Files:**
- Modify: `lib/src/screens/library_screen.dart`

**Step 1: Write minimal implementation**

Extract the shared checklist row builder, estimate the library block height from row height, row gaps, and list padding, and switch to a centered non-scrollable list when that block fits inside the viewport.

**Step 2: Keep existing behaviors intact**

Preserve onboarding gating, swipe actions, reorder handles, and the floating action button clearance.

### Task 3: Verify the focused screen suite

**Files:**
- Test: `test/screens/library_screen_test.dart`
- Test: `test/screens/run_screen_test.dart`

**Step 1: Run focused tests**

Run: `flutter test test/screens/library_screen_test.dart test/screens/run_screen_test.dart`

Expected: PASS
