# iOS Submission Pack

> Historical 1.1 copy-and-paste pack. For future releases, follow
> [the release runbook](release-runbook.md) first, then take the metadata
> from the current platform copy file.

Last updated: 2026-03-20

This is the simple version.

Think of the release like putting a school project in a folder before handing it to the teacher.

We need 4 things:

1. The app file
2. The store page words
3. The screenshots
4. The little review notes for Apple

## Our Current Release Snapshot

- App name: `AllCheck`
- Chinese name: `妥妥单`
- Version: `1.1`
- Build: `5`
- Platform for this submission: `iPhone only`
- Support URL: `https://gallantguo.com/allcheck/support/`
- Privacy Policy URL: `https://gallantguo.com/allcheck/privacy/`

## The Easy Order

Do these in order.

### Step 1: Open the app record in App Store Connect

Go to:

- `App Store Connect`
- `Apps`
- `AllCheck`

If Apple shows lots of boxes, that is normal. We are just filling them one by one.

### Step 2: Fill the words Apple shows to customers

Use the copy from `docs/release/ios-app-store-metadata.md`.

For the `What’s New in This Version` field, paste the `What’s New in 1.1`
section from that file.

The main pieces are:

- app name
- subtitle
- description
- promotional text
- keywords
- category
- support URL
- privacy policy URL
- copyright

### Step 3: Fill App Privacy

Go to `App Privacy`.

Use these answers:

- Data collection: `No, we do not collect data from this app`
- Tracking: `No`
- Privacy policy URL: use the live privacy page URL

Then click `Publish` on the App Privacy page.

### Step 4: Fill pricing and availability

Go to `Pricing and Availability`.

Recommended settings for first launch:

- Price: `Free`
- Base country or region: pick the one you normally use
- Availability: all countries you want, or start smaller if you prefer
- Tax category: choose the most ordinary app/software category that fits a general productivity utility

### Step 5: Fill App Information

Go to `App Information`.

Check these:

- name is `AllCheck`
- primary category is `Productivity`
- secondary category is `Utilities`
- age rating questionnaire is completed
- content rights are answered

For age rating, answer honestly and keep it simple. This app does not have violent, sexual, gambling, or user-generated content.

### Step 6: Prepare the screenshots

Minimum screenshot plan:

1. Library screen with starter checklists
2. Adding a one-time item to Leave Home
3. Run screen in a ready state
4. Edit screen while creating a checklist
5. Settings screen

Suggested caption lines:

1. `Repeat routines. One clear answer.`
2. `See what is done and what is left.`
3. `Finish with a ready-or-not verdict.`
4. `Build your own reusable checklist.`
5. `Adjust reset, language, and support.`

### Step 7: Upload the app from Xcode

On your Mac:

1. Open `ios/Runner.xcworkspace`
2. Make sure the scheme is `Runner`
3. Choose any iPhone device target
4. Click `Product`
5. Click `Archive`
6. When Organizer opens, click `Validate App`
7. Then click `Distribute App` or upload to App Store Connect

After upload, wait for Apple to process the build.

### Step 8: Attach the build to the version

Back in App Store Connect:

1. Open the iOS version page
2. Scroll to `Build`
3. Choose the new processed build

Make sure the version/build matches:

- `1.1`
- build `5`

### Step 9: Fill App Review Information

Apple sees this part. Customers do not.

Fill:

- Contact name: your real name
- Contact email: your real email
- Contact phone: your real phone
- Sign-in required: `No`

Paste these review notes:

```text
AllCheck is the iPhone version of a local-first checklist app. It does not require an in-app account or sign-in. A separate macOS companion app is available; private iCloud checklist sync is optional, and reviewers can use the iPhone app fully without iCloud.

Suggested review path:

1. Open any checklist from the library.
2. Check items and confirm the verdict changes from `Not ready` to `Ready`.
3. Tap **View record** and check the saved steps and time.
4. Tap **Check again**. Confirm the new run starts with empty checkboxes.

The app requests Motion access only to support the optional shake-to-reset gesture on supported iPhones. It requests notification access only when a user chooses to schedule a checklist reminder. Reviewers do not need to shake the device to test reset behavior. They can ignore or deny the motion permission and use the reset icon during an unfinished check.

If needed, reviewers can also open Settings and change Reset behavior to `Long press`.
```

### Step 10: Choose how the app goes live

Recommended choice:

- `Manually release this version`

That means:

- Apple can approve it
- but it will not go live until you press the final button yourself

This is safer for a first release.

### Step 11: Submit it

When every required box is filled:

1. Click `Add for Review`
2. Then click `Submit for Review`

After that, Apple becomes the teacher grading the homework.

## Copy-Paste Pack

### App Name

`AllCheck`

### Subtitle

`Routines you can trust`

### Description

```text
AllCheck turns the routines you repeat into reusable checklists with one clear answer: ready or not ready.

Use it for the moments where a missed step matters:

- Ready to leave home
- Ready to board a flight
- Ready to send an email
- Ready to hand off a project

Create a checklist once, run it whenever you need it, and see exactly what is left before you go. When every item is complete, AllCheck gives you a clear ready verdict.

AllCheck is now also available for Mac. If you use the companion app on both your iPhone and Mac, checklist definitions can privately sync through iCloud. You can also use AllCheck entirely on one device. Current checklist runs, completion history, and reminders remain on the device where you use them.

Set a reminder, pick up where you left off, or start a fresh check. Add a one-time item like a gift for a friend, or keep it for every check. Review what you checked and when. Older records show the completion date and time.

Use AllCheck in English, Simplified Chinese, Japanese, or Korean.

No in-app account. No ads. No analytics. No third-party tracking.
```

### Promotional Text

`Now on Mac: privately sync reusable checklists with iCloud, schedule reminders, and see completion history.`

### What’s New in This Version

```text
AllCheck 1.1 is a major update:

• AllCheck for Mac: use your checklists on iPhone and Mac. Checklist definitions can privately sync through iCloud.
• Reminders: add one-time or repeating reminders to any checklist.
• Completion history: see when a checklist was finished and how often you have completed it.
• Languages: use AllCheck in English, Simplified Chinese, Japanese, or Korean.
• Keep one-time items separate from your usual list and review past checks.
```

### Keywords

`routine,packing,travel,ready,work,email,local,preflight`

### Categories

- Primary: `Productivity`
- Secondary: `Utilities`

### Copyright

`2026 Guolite`

### Support URL

`https://gallantguo.com/allcheck/support/`

### Privacy Policy URL

`https://gallantguo.com/allcheck/privacy/`

### Export Compliance

Use this direction:

- If App Store Connect asks about encryption, choose the path for encryption limited to Apple’s operating system.
- Extra export-compliance documentation: `Not required`
- The app already includes `ITSAppUsesNonExemptEncryption = NO` in iOS.

### Privacy Answers

Use this direction:

- No data collected
- No tracking
- No account required
- No analytics
- No advertising
- Motion permission is only for optional shake-to-reset
- Notification permission is only for checklist reminders the user chooses to schedule
- The paired Apple Watch receives current checklist progress and one-time items.

## Little Warnings

- The support page Apple sees should include real contact info. Your live support URL should already do that.
- The subtitle must stay short.
- Do not guess on the age rating questionnaire. Just answer truthfully.
- For 1.1, paste the prepared `What’s New in This Version` copy above.

## If You Get Stuck

If App Store Connect complains, it is usually one of these:

1. no build attached
2. privacy not published
3. age rating not filled
4. screenshots missing
5. support or privacy URL missing

If you want, the next thing I can do is turn this into a live submission checklist with boxes you can tick off one by one while you are in App Store Connect.
