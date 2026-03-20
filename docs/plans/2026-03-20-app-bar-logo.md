# App Bar Logo Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Replace the library screen's text app-bar title with the provided `AllSet` wordmark image, using a transparent background asset that still exposes accessible app-name semantics.

**Architecture:** Store a processed transparent PNG under a new branding assets folder, register it in `pubspec.yaml`, and render it from a small reusable title widget in the library app bar. Update the existing widget tests first so they check for the logo widget instead of a text title, then run the focused suite to confirm the change works.

**Tech Stack:** Flutter, Dart widget tests, PNG asset processing

---

### Task 1: Update tests for the logo title

**Files:**
- Modify: `test/widget_test.dart`
- Modify: `test/screens/library_screen_test.dart`
- Modify: `test/screens/settings_screen_test.dart`

**Step 1: Write the failing test**

Change the library-screen expectations from visible app-name text to a keyed logo widget and a localized semantics label.

**Step 2: Run test to verify it fails**

Run: `flutter test test/widget_test.dart test/screens/library_screen_test.dart test/screens/settings_screen_test.dart`

Expected: FAIL because the app bar still renders text.

### Task 2: Add the processed wordmark asset

**Files:**
- Create: `assets/branding/allset_wordmark.png`
- Modify: `pubspec.yaml`

**Step 1: Generate the transparent asset**

Process `/Users/guolite/Downloads/AllSet.png` into a cropped transparent PNG suitable for the app bar.

**Step 2: Register the asset**

Add the new branding asset path under Flutter assets in `pubspec.yaml`.

### Task 3: Render the logo in the app bar

**Files:**
- Modify: `lib/src/screens/library_screen.dart`

**Step 1: Write minimal implementation**

Replace the text title with a small image widget keyed for tests and labeled for accessibility.

**Step 2: Run tests to verify it passes**

Run: `flutter test test/widget_test.dart test/screens/library_screen_test.dart test/screens/settings_screen_test.dart`

Expected: PASS
