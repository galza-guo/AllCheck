# iOS Release Checklist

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

## Manual iPhone QA

Use a physical iPhone for the final pass:

- Fresh install shows onboarding and completes without dead ends.
- `Leave Home` onboarding checklist can be checked, unchecked, completed, and reset.
- The motion permission copy is understandable and the app still works if motion access is denied.
- The reset icon works on the run screen and the long-press fallback still works when selected in Settings.
- The share entry is visible from the run screen overflow menu.
- Duplicate, delete, and reorder all work from the library.
- The Settings screen opens from the library app bar after onboarding is complete.
- Privacy Policy and Support open from Settings and the copy reads naturally in English and Chinese.
- Reinstalling the app resets onboarding as expected.
- Upgrading over an existing install keeps saved checklists intact.

## Archive And Upload

1. Bump the version in `VERSION`, then run `scripts/sync_version_from_file.sh`.
2. Open `ios/Runner.xcworkspace` in Xcode.
3. Select the `Runner` scheme and any iPhone device target.
4. Choose `Product` -> `Archive`.
5. In Organizer, validate the archive and upload it to App Store Connect.
6. After the upload finishes, attach the metadata from `docs/release/ios-app-store-metadata.md`.

## Submission Notes

- This build is intentionally iPhone-only.
- Xcode Cloud can use `VERSION` as the watched path for archive workflows; `ci_scripts/ci_post_clone.sh` syncs it into `pubspec.yaml` before the build starts.
- Publish `docs/release/privacy-policy.md` and `docs/release/support.md` to stable public URLs before filling App Store Connect.
- Add the App Review notes from `docs/release/ios-app-store-metadata.md` verbatim unless review feedback requires a change.
