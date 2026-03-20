# Branding Refresh Icons Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Replace the library top-bar wordmark with the latest `NewAllCheck.png` artwork and regenerate packaged app icons from the same branding, using a white-background icon by default and adding a prepared dark inverted source where platform packaging can support it cleanly.

**Architecture:** Keep the current Flutter app-bar logo code and asset path stable, but replace the underlying image with a newly processed transparent wordmark from the latest artwork. Generate square icon source images from the same artwork, then export the required sizes into each platform’s existing asset layout for iOS, macOS, Android, and Windows.

**Tech Stack:** Flutter assets, Apple asset catalogs, Android launcher bitmaps, Windows ICO generation, Python Pillow

---

### Task 1: Refresh the top-bar wordmark asset

**Files:**
- Modify: `assets/branding/allset_wordmark.png`
- Verify: `lib/src/screens/library_screen.dart`

**Step 1: Regenerate the transparent wordmark**

Process `/Users/guolite/Downloads/NewAllCheck.png` into a cropped transparent PNG suitable for the app bar.

**Step 2: Keep the existing wiring**

Reuse the current keyed app-bar image path so existing tests continue to verify the title bar behavior.

### Task 2: Generate square app icon source art

**Files:**
- Create: `assets/branding/allcheck_app_icon_light.png`
- Create: `assets/branding/allcheck_app_icon_dark.png`

**Step 1: Create default light icon art**

Place the wordmark on a white square canvas with padding sized for launcher icon exports.

**Step 2: Create dark inverted source art**

Prepare a black-background, white-wordmark source image for platforms or future tooling that support dark icon variants.

### Task 3: Export platform icon assets

**Files:**
- Modify: `ios/Runner/Assets.xcassets/AppIcon.appiconset/*`
- Modify: `macos/Runner/Assets.xcassets/AppIcon.appiconset/*`
- Modify: `android/app/src/main/res/mipmap-*/ic_launcher.png`
- Modify: `windows/runner/resources/app_icon.ico`

**Step 1: Export required sizes**

Render the light icon source into each platform’s current icon size set.

**Step 2: Preserve existing platform wiring**

Update the icon files in place so no manifest or project-file changes are needed for the default icon refresh.

### Task 4: Verify

**Files:**
- Test: `test/widget_test.dart`
- Test: `test/screens/library_screen_test.dart`
- Test: `test/screens/settings_screen_test.dart`

**Step 1: Run focused Flutter tests**

Run: `./flutterw test test/widget_test.dart test/screens/library_screen_test.dart test/screens/settings_screen_test.dart`

Expected: PASS

**Step 2: Spot-check generated assets**

Confirm the regenerated wordmark and icon source files exist at the expected paths and match the intended light/dark treatments.
