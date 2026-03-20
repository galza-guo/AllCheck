# Library Logo Size Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Increase the library header wordmark size slightly by rendering it at `50` points tall.

**Architecture:** Add a focused widget test that asserts the logo image height, then change the library screen's `Image.asset` height from `34` to `50`. Keep everything else unchanged.

**Tech Stack:** Flutter, Dart widget tests

---

### Task 1: Update the library logo test

**Files:**
- Modify: `test/screens/library_screen_test.dart`

**Step 1: Write the failing test**

Assert that the app-bar logo image renders at height `50`.

**Step 2: Run test to verify it fails**

Run: `./flutterw test test/screens/library_screen_test.dart`

Expected: FAIL because the logo still renders at height `34`.

### Task 2: Implement the logo height change

**Files:**
- Modify: `lib/src/screens/library_screen.dart`

**Step 1: Write minimal implementation**

Change the library wordmark image height to `50`.

**Step 2: Verify and commit**

Run focused tests and analysis, then commit only the logo-size files.
