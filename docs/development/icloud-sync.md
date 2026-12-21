# iCloud Sync

AllCheck synchronizes checklist definitions through the user's private CloudKit
database. The app does not create or maintain AllCheck accounts.

## What Syncs

- Checklist title and action label
- Checklist items and item order
- Checklist library order
- Checklist creation and deletion

One-time items, progress, completion records and reminders stay out of iCloud.
The paired Watch receives the current run and the reusable steps for its next
run directly from iPhone. It sends item changes with the run ID and tap time.
A reset starts a new run. A late tap on a different item within the same run
can still apply.

A run keeps its steps from the first change. Template edits from other devices
apply to the next check. Only template changes request a new upload. Launch,
resume and manual refresh also fetch remote changes. Before the first successful
read, untouched starter lists yield to personalized cloud lists. A second failed
save leaves an error until a later sync succeeds.

All local changes are saved before a CloudKit request. The app merges edits per
checklist and retains deletion markers so a device that was offline can safely
catch up later.

## Apple Configuration

The source projects are configured for container `iCloud.Gallant.G.AllCheck`.
Before running a signed build for the first time:

1. Sign in to the Apple developer account in Xcode beta.
2. Open `ios/Runner.xcworkspace` and `macos/Runner.xcworkspace`.
3. Confirm both Runner targets use team `T96QFDVD9V` and bundle identifier
   `Gallant.G.AllCheck`.
4. In Signing & Capabilities, confirm CloudKit is enabled and both targets select
   `iCloud.Gallant.G.AllCheck`. Create the container there if it does not exist.
5. Run a signed development build while signed in to iCloud. The first save
   creates the development `AllCheckLibrary` record type.
6. Before TestFlight or App Store release, deploy the CloudKit development schema
   to production in CloudKit Console.

CloudKit cannot be exercised by an unsigned build. If iCloud is unavailable,
AllCheck continues using its local files and shows the status in Settings.

Apple reference: [Configuring iCloud services](https://developer.apple.com/documentation/xcode/configuring-icloud-services).
