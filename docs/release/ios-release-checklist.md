# iOS Release Checklist

> This is the engineering and QA checklist. For the current end-to-end
> release procedure, use [the release runbook](release-runbook.md). Xcode
> Cloud is the preferred upload path.

## Engineering Gates

Run these commands from the repo root before archiving:

```bash
./flutterw pub get
./flutterw analyze
./flutterw test
./flutterw test integration_test/ios_release_smoke_test.dart -d "<iphone-simulator-id>"
./flutterw build ios --release --no-codesign
```

If a simulator is not already booted, list one first:

```bash
xcrun simctl list devices available
```

If Flutter cannot select a simulator with the Watch companion attached, build
the smoke test for the generic simulator destination. Use a disposable booted
simulator for this test. Install the resulting Runner.app there, launch it and
check the Runner console for the test result. Rebuild with the normal entry
point afterward.

```bash
scripts/build-ios-simulator.sh FLUTTER_TARGET=integration_test/ios_release_smoke_test.dart
```

## Manual iPhone QA

Use a physical iPhone for the final pass:

- First launch opens the library. A deliberately empty library stays empty after relaunch.
- The optional example in Settings can be dismissed or completed without changing personal progress or history.
- The motion permission copy is understandable and the app still works if motion access is denied.
- The reset icon works on the run screen and the long-press fallback still works when selected in Settings.
- Add a one-time item, relaunch, finish, review the record and check again. The extra appears only in the previous record.
- Add an item for every check and add another from a record. Verify both appear next time.
- Correct the last tap and check it again. Confirm one record remains.
- Use the Home Screen icon menu and a reminder to open a partial and a completed list.
- Duplicate, delete, and reorder all work from the library.
- The Settings screen opens from the library app bar.
- Privacy Policy and Support open from Settings and the copy reads naturally in English and Chinese.
- Upgrading over an existing install keeps saved checklists intact.

## Manual Apple Watch QA

- The Watch library appears after opening the iPhone app once.
- Library progress rings match the current iPhone checklist state.
- Check again while offline and verify the next run excludes one-time items. Reconnect and confirm the phone receives the changes in order.
- After a phone restart of a check, a late Watch tap on the previous run prompts review and leaves the new run alone.
- Checking and unchecking items produces haptic feedback and syncs to iPhone.
- Completing the final item shows the full-screen localized ready celebration.
- Swipe-left reset and the in-checklist Reset action both clear the current run after confirmation.
- The Watch retains cached checklists and queues changes when the iPhone is temporarily unreachable.
- English, Simplified Chinese, Japanese, and Korean interface strings display correctly.

## Archive And Upload

1. Bump the version in `VERSION`, then run `scripts/sync_version_from_file.sh`.
2. Commit and push the release version to `main`.
3. Let the Xcode Cloud **Archive – iOS** workflow upload the build to App
   Store Connect.
4. After Apple processes it, attach the new build and metadata in App Store
   Connect.

Only use a local Xcode archive as a fallback on a non-beta macOS machine with
the current stable Xcode. Do not upload an archive created on the beta-macOS
development machine: Apple rejects its build-host stamp.

## Submission Notes

- This build supports iPhone and includes an Apple Watch companion app. Checklist creation and editing remain on iPhone.
- Xcode Cloud can use `VERSION` as the watched path for archive workflows; `ci_scripts/ci_post_clone.sh` syncs it into `pubspec.yaml` before the build starts.
- Publish `docs/release/privacy-policy.md` and `docs/release/support.md` to stable public URLs before filling App Store Connect.
- Add the App Review notes from `docs/release/ios-app-store-metadata.md` verbatim unless review feedback requires a change.
