# Run Verdict Typography Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Make the checklist verdict line use bold emphasis only on `Ready` / `Not ready`, with the remainder in regular weight and no italics.

**Architecture:** Update the run-screen widget test first so it expects non-italic emphasis and regular trailing text, then adjust the verdict `TextSpan` construction in the shared bottom verdict widget. Keep all layout and copy unchanged.

**Tech Stack:** Flutter, Dart widget tests

---

### Task 1: Update the run-screen verdict test

**Files:**
- Modify: `test/screens/run_screen_test.dart`

**Step 1: Write the failing test**

Change the verdict style assertions so the leading emphasized word is bold but not italic, and the trailing text is not bold.

**Step 2: Run test to verify it fails**

Run: `./flutterw test test/screens/run_screen_test.dart`

Expected: FAIL because the current verdict still uses italic emphasis and bold weight for the whole phrase.

### Task 2: Adjust the verdict text styling

**Files:**
- Modify: `lib/src/screens/run_screen.dart`

**Step 1: Write minimal implementation**

Update the shared verdict span so the emphasized word uses bold weight without italics, and the remainder uses regular weight.

**Step 2: Verify and commit**

Run focused tests and analysis, then commit only the verdict typography files.
