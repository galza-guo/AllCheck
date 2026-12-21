# AllCheck

AllCheck, also called 妥妥单, is a local-first Flutter app for reusable,
verdict-oriented checklists.
It is designed for repeated personal or work routines where the goal is not just
to finish tasks, but to leave with confidence:

- `Not ready to leave home`
- `Ready to leave home`
- `Not ready to send email`
- `Ready to send email`

## How it works

- Tap a list to start, resume an unfinished check or check again after a dated completion.
- Add an item for this check only, or choose **Every time** to keep it on the reusable list.
- The first change saves the steps for this run. Editing the reusable list affects future checks.
- Checking the last item saves a dated record. Correct a tick to withdraw it, or add a missing step for future checks from the record.
- Start over on an unfinished check and use **Undo** to restore it before making a new change.
- Long-press a list to reorder it. Open the first four lists from the iPhone app icon menu or the first nine with Command–1 through Command–9 in the Mac library.
- Create, edit, duplicate, and delete checklist templates
- Local-first storage with starter checklists
- Private iCloud sync for checklist definitions across iOS and macOS
- Native Apple Watch companion for checking, resetting, and viewing current progress
- Device-local run progress, completion history, and reminders
- Optional guided example in Settings with separate practice data

## Project Layout

The repo is intentionally flat:

- [`lib/main.dart`](lib/main.dart): app entry point
- [`lib/src/app.dart`](lib/src/app.dart): app shell and theme
- [`lib/src/state/app_state.dart`](lib/src/state/app_state.dart): checklist state and actions
- [`lib/src/data`](lib/src/data): persistence and starter data
- [`lib/src/screens`](lib/src/screens): library, run, and edit screens
- [`ios/AllCheckWatch`](ios/AllCheckWatch): native watchOS companion interface
- [`test`](test): model, state, and widget coverage

## Local Development

The Flutter SDK is installed at `~/.local/share/flutter` on this machine. Use the
repo-local wrapper so you do not need a global PATH change:

```bash
./flutterw pub get
./flutterw test
./flutterw analyze
./flutterw run -d macos
./scripts/build-ios-simulator.sh
```

## Notes

- The current setup is verified for macOS development. The unsigned iOS simulator
  build also compiles the Watch companion. Use `scripts/build-ios-simulator.sh`:
  on Xcode 27.2, Flutter's concrete-device Watch-companion build path rejects the
  simulator destination, while Xcode's generic simulator destination works.
  The script selects installed Xcode per command and does not change global tools.
- On 4 November 2026, analysis was clean and all 105 Flutter tests passed. The
  iOS/Watch simulator build passed with Xcode 27.2. Physical iCloud sync, paired
  Watch reconnect/haptics and release acceptance remain in the release checklist.
- iOS and macOS use the same Flutter interface and the same private CloudKit
  container. See [`docs/development/icloud-sync.md`](docs/development/icloud-sync.md)
  for the one-time Apple Developer setup.
- Flutter doctor still reports missing Android command-line tools and Android
  license acceptance on this machine, so Android builds are not fully ready yet.
