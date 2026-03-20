# iOS Submission Pack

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
- Version: `1.0.0`
- Build: `2`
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
2. Onboarding overlay on first launch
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

- `1.0.0`
- build `2`

### Step 9: Fill App Review Information

Apple sees this part. Customers do not.

Fill:

- Contact name: your real name
- Contact email: your real email
- Contact phone: your real phone
- Sign-in required: `No`

Paste these review notes:

```text
AllCheck is an iPhone-only, local-first checklist app. It does not require an account or sign-in.

Suggested review path:

1. Open any checklist from the library.
2. Check items and confirm the verdict changes from `Not ready` to `Ready`.
3. Tap the visible reset icon above the verdict bar.
4. Confirm `Start over`.

The app requests Motion access only to support the optional shake-to-reset gesture on supported iPhones. Reviewers do not need to shake the device to test reset behavior. They can ignore or deny the motion permission and still use the visible reset icon.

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
AllCheck is a local-first checklist app for repeatable moments when you want a clear answer before you move on.

It is built for routines that happen again and again:

- Ready to leave home
- Ready to board a flight
- Ready to send an email
- Ready to hand off a project

Create reusable checklists, run them any time, and watch the verdict change as you go:

- Not ready to leave home
- Ready to leave home
- Not ready to send email
- Ready to send email

All checklist data stays on the device. There is no account, no cloud setup, no ads, and no third-party tracking.
```

### Promotional Text

`Turn repeat routines into reusable checklists and get a clear ready-or-not answer before you go.`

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
- Sharing happens only when the user chooses the system share action

## Little Warnings

- The support page Apple sees should include real contact info. Your live support URL should already do that.
- The subtitle must stay short.
- Do not guess on the age rating questionnaire. Just answer truthfully.
- For the first version of the app, `What’s New in This Version` is not normally required.

## If You Get Stuck

If App Store Connect complains, it is usually one of these:

1. no build attached
2. privacy not published
3. age rating not filled
4. screenshots missing
5. support or privacy URL missing

If you want, the next thing I can do is turn this into a live submission checklist with boxes you can tick off one by one while you are in App Store Connect.
