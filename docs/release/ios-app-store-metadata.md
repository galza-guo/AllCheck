# iOS App Store Metadata

This file is the source of truth for the App Store Connect record for the iOS release.

## Before Filling App Store Connect

- Publish `docs/release/privacy-policy.md` at a stable public HTTPS URL.
- Publish `docs/release/support.md` at a stable public HTTPS URL.
- Use the final public URLs below in App Store Connect.

The repo had no configured git remote on March 18, 2026, so the markdown files in `docs/release/` are draft source material, not yet public endpoints.

## Core Fields

- App Name: `AllCheck`
- Subtitle: `Routines you can trust`
- Category: `Productivity`
- Secondary Category: `Utilities`
- Keywords: `routine,packing,travel,ready,work,email,local,preflight`
- Copyright: `2026 Guolite`

## URLs

- Support URL: `https://gallantguo.com/allcheck/support/`
- Privacy Policy URL: `https://gallantguo.com/allcheck/privacy/`

## Description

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

## Promotional Text

Turn repeat routines into reusable checklists and get a clear ready-or-not answer before you go.

## App Privacy Answers

Based on the current app behavior:

- Data collection: `No data collected`
- Tracking: `No`
- Accounts or sign-in: `No`
- Analytics: `No`
- Advertising: `No`
- Motion access: used only on-device for the optional shake-to-reset gesture
- Sharing: only when initiated by the user through the system share sheet

Reconfirm these answers if app behavior changes before submission.

## Export Compliance

- If App Store Connect asks, choose the path for encryption limited to Apple’s operating system.
- Extra export-compliance documentation: `Not required`
- Xcode declaration: `ITSAppUsesNonExemptEncryption = NO`

Reconfirm this if the app adds custom encryption or VPN/security features before submission.

## Screenshots

Provide iPhone screenshots only for this release.

Capture at least these flows:

1. Library screen with starter checklists
2. Onboarding overlay on first launch
3. Run screen in a ready state
4. Edit screen while creating a checklist
5. Settings screen with Privacy Policy and Support rows

If App Store Connect requests only one iPhone screenshot set, upload the highest required iPhone size and let Apple scale down to smaller iPhone displays.

### Suggested Screenshot Captions

Use these as your overlay text or screenshot planning lines if you want:

1. `Repeat routines. One clear answer.`
2. `See what is done and what is left.`
3. `Finish with a ready-or-not verdict.`
4. `Build your own reusable checklist.`
5. `Adjust reset, language, and support.`

## App Review Notes

AllCheck is an iPhone-only, local-first checklist app. It does not require an account or sign-in.

Suggested review path:

1. Open any checklist from the library.
2. Check items and confirm the verdict changes from `Not ready` to `Ready`.
3. Tap the visible reset icon above the verdict bar.
4. Confirm `Start over`.

The app requests Motion access only to support the optional shake-to-reset gesture on supported iPhones. Reviewers do not need to shake the device to test reset behavior. They can ignore or deny the motion permission and still use the visible reset icon.

If needed, reviewers can also open Settings and change Reset behavior to `Long press`.

## App Review Contact Template

Fill these with your own details in App Store Connect:

- Contact name: `[your name]`
- Contact email: `[your email]`
- Contact phone: `[your phone number]`
- Sign-in required: `No`

## Age Rating Recommendation

Answer the questionnaire honestly. Based on the current app behavior, the likely direction is:

- No violence
- No sexual content
- No gambling
- No alcohol, tobacco, or drug references
- No horror themes
- No user-generated content
- No ads
- No unrestricted web browsing

Apple calculates the final rating from your answers.
