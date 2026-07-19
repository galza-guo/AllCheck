# AllCheck App Store Release Runbook

Use this for every future iOS and macOS release. It is written for the
normal release path: build with **Xcode Cloud**, then submit through App Store
Connect. This avoids the beta-macOS build stamp that caused Apple to reject
the first 1.1 uploads.

## The short version

1. Change the version in `VERSION` only, commit and push it to `main`.
2. Run the Flutter checks locally.
3. Update the store words and screenshots for both platforms.
4. Let Xcode Cloud archive and upload the iOS and Mac builds.
5. In App Store Connect, attach the newly processed builds, check the store
   pages, and submit when you are happy.

## Before starting

- Decide the customer-facing version, for example `1.2`.
- Write down the important changes for the “What’s New” text.
- Make sure the public Support and Privacy Policy URLs still work.
- Do not start a release if there is already a version under review, unless
  this is an intentional replacement build.

## 1. Set the version correctly

`VERSION` is the source of truth. Do **not** edit only `pubspec.yaml`.
The Xcode Cloud scripts copy `VERSION` into `pubspec.yaml` before each build,
so a pubspec-only change is lost in the cloud build.

For the next minor release, change `VERSION` from something like:

```text
1.1.0+5
```

to:

```text
1.2.0+1
```

Then run:

```bash
scripts/sync_version_from_file.sh
```

This keeps the version naming simple:

| Place | Version |
| --- | --- |
| App Store release page | `1.2` |
| Flutter/iOS bundle | `1.2.0` |
| Mac App Store | `1.2` |

Flutter uses the three-part `1.2.0` form inside the app bundle. In App Store
Connect, create and present the public release as `1.2`; customers do not need
to see an extra `.0` in the store listing.

The number after `+` is an internal Flutter build number. Xcode Cloud also
gives each cloud archive its own increasing build number for App Store
Connect. Let Xcode Cloud do that; do not keep retrying the same uploaded
build number.

Commit the version change and the synced files together, then push to `main`.

Important: a push to `main` starts the release workflows. Once a clean release
build is running, avoid unrelated pushes until it has finished. They create
extra cloud builds and make it easier to attach the wrong one.

## 2. Check the app before uploading

From the repository root, run:

```bash
./flutterw pub get
./flutterw analyze
./flutterw test
./flutterw build ios --release --no-codesign
./flutterw build macos --release
```

Also do a quick real-device check of the change you are releasing. For a
larger feature, test the whole path a customer will use, not just the new
screen.

## 3. Update the App Store material

Use these files as the starting point, then update them for the new release:

- iPhone copy: `docs/release/ios-app-store-metadata.md`
- Mac copy: `docs/release/macos-app-store-metadata.md`
- Mac screenshots: `docs/release/mac-app-store-screenshots/`
- Privacy policy: `docs/release/privacy-policy.md`
- Support page: `docs/release/support.md`

For both iOS and macOS, check:

- promotional text;
- full description, if the release changes the product story;
- “What’s New”;
- screenshots if the visible interface changed;
- review notes, permissions, privacy answers, and support contact;
- copyright year.

Do not copy an old build number from the metadata files. Use the newly
processed Xcode Cloud build shown in App Store Connect.

## 4. Xcode Cloud setup — do this once

The workflows are already set up. Keep these settings if you ever need to
repair or recreate one.

### iOS workflow

- Workspace: `ios/Runner.xcworkspace`
- Scheme: `Runner` — never `Pods-Runner`
- Action: **Archive – iOS**
- Distribution preparation: **App Store Connect**
- Xcode: **Latest Release**, not beta
- Start conditions: manual `main` and branch changes on `main`

### macOS workflow

- Workspace: `macos/Runner.xcworkspace`
- Scheme: `Runner` — never `Pods-Runner`
- Action: **Archive – macOS**
- Destination: **Any Mac**
- Distribution preparation: **App Store Connect**
- Xcode: **Latest Release**, not beta
- Start conditions: manual `main` and branch changes on `main`

The post-clone scripts are part of the release setup and must stay in place:

- `ios/ci_scripts/ci_post_clone.sh`
- `macos/ci_scripts/ci_post_clone.sh`

They install Flutter and CocoaPods on Apple’s clean cloud machines. The
`flutter build … --config-only` lines are essential: they generate Flutter’s
temporary Xcode file lists before Xcode starts the archive.

## 5. Build and upload

After the version commit reaches `main`, open:

`App Store Connect → Apps → AllCheck → Xcode Cloud → Builds`

Both workflows should start automatically. If one does not, use **Start Build**,
choose its workflow, then choose the `main` branch.

Wait for the following results:

- iOS: **Archive – iOS** succeeds and “Prepare Build for App Store Connect”
  passes.
- macOS: **Archive – macOS** succeeds and “Prepare Build for App Store
  Connect” passes.

Then open `TestFlight` in App Store Connect. The new iOS and macOS build may
briefly say **Processing**. Wait until it says **Ready to Submit** before
attaching it to the App Store version page.

## 6. Prepare the two App Store submissions

For each platform separately:

1. Go to `Distribution` and open the pending version (for example, `1.2`).
2. In the **Build** section, remove any old invalid attachment.
3. Attach the newest processed build from Xcode Cloud.
4. Save the page.
5. Paste the current metadata and upload the correct screenshots.
6. Check App Privacy, age rating, pricing, availability, and the App Review
   contact details.
7. Read the full page once as a customer would see it.

Only after both pages look right should you use **Add for Review** and
**Submit for Review**. Choose the release timing deliberately; **Manually
release this version** is the safer choice when you want a final check after
Apple approves it.

## If something fails

| What Apple says | What it means | What to do |
| --- | --- | --- |
| “Unsupported SDK or Xcode version” | The archive came from beta tooling or a beta macOS host. | Do not retry with Transporter from that Mac. Build with Xcode Cloud’s **Latest Release** workflow. |
| “Bundle version must be higher” | Apple has already seen that exact build number. | Start a new Xcode Cloud build; do not re-upload the same archive. |
| `FlutterOutputs.xcfilelist` or `FlutterInputs.xcfilelist` missing | The cloud machine was not configured by Flutter before Xcode archived it. | Confirm the platform post-clone script still runs `flutter build … --config-only`, then push a repair and rebuild. |
| Build is successful but not visible on the version page | Apple is still processing it. | Check TestFlight’s **Build Uploads** list and wait for **Ready to Submit**. |

## What not to do

- Do not select `Pods-Runner` as the Xcode Cloud product or scheme.
- Do not build App Store uploads on a beta macOS machine, even if the Xcode
  app itself looks like a stable release.
- Do not use Transporter to retry an archive that Apple already rejected for
  its SDK or host stamp.
- Do not edit only `pubspec.yaml` for a release version.
- Do not push unrelated work while the release archive is running.

## Current 1.1 history

The successful release uploads were made by Xcode Cloud on Xcode 26.6 and
Apple’s stable macOS 26.5.1 host:

- iOS build 8
- macOS build 7

Those are the builds to use for the 1.1 submission. Earlier 1.1 builds made
on the local beta-macOS machine were invalid and should remain detached from
the release pages.
