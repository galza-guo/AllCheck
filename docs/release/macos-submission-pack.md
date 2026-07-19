# AllCheck for Mac — Submission Steps

> Historical 1.1 submission pack. For future releases, follow
> [the release runbook](release-runbook.md). It records the proven Xcode Cloud
> upload path and the fixes required for clean cloud machines.

This is the short, practical path to submit version 1.1 (build 5).

## What Is Already Prepared

- Version source: `VERSION` is `1.1.0+5`.
- Customer-facing Mac version: `1.1 (5)`.
- Five ready-to-upload Mac screenshots: `docs/release/mac-app-store-screenshots/`.
- Store copy and App Review notes: `macos-app-store-metadata.md`.
- Mac bundle export-compliance declaration.
- A universal release build has passed locally for both Apple silicon and Intel Macs.
- Xcode Cloud scripts are ready to create the universal version `1.1` (build
  `5`) archive on Apple’s hosted build machines.

## Upload Status

Builds `3` and `4` were made on a Mac running macOS 27 beta. Even though build
`4` used stable Xcode 26.6, App Store Connect rejects the beta operating-system
stamp. Do not use either build. Build `5` must come from Xcode Cloud or another
non-beta macOS build machine.

## The Remaining Mac App Store Steps

1. Publish the privacy and support pages at the URLs in `macos-app-store-metadata.md`. Replace the placeholder support email first.
2. In App Store Connect, open the Mac version `1.1` for AllCheck.
3. Copy the fields from `macos-app-store-metadata.md` and upload the five PNGs in their numbered order.
4. Complete pricing, availability, age rating, and App Review contact details with your own choices and contact information.
5. When Xcode Cloud finishes processing build `5`, attach it to version `1.1`.
6. If a further rebuild is needed, use Xcode 26.6 (normally
   `/Applications/Xcode.app`), not `/Applications/Xcode-beta.app`:

   ```bash
   DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer \
   xcodebuild -workspace macos/Runner.xcworkspace \
   -scheme Runner \
   -configuration Release \
   -destination 'generic/platform=macOS' \
   -archivePath "$PWD/build/archives/AllCheck-1.1-store.xcarchive" \
   archive
   ```

   Export the archive for **App Store Connect**. Apple may show this as
   cloud-managed distribution signing; that is valid.

7. Submit for review after the build, screenshots, and store information are
   complete.

Choose **Manually release this version** for a first Mac launch. Apple can approve
the app, but you retain the final go-live button.

## Tooling Note

The repository includes a small `macos/Runner/Tools/lipo` build wrapper. It
works around an Xcode 27 beta change that otherwise prevents Flutter from
verifying a universal framework. It does not change the app binary; it lets
Flutter verify Apple silicon and Intel slices one at a time.
