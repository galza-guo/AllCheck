# iOS App Store Metadata

This file is the source of truth for the App Store Connect record for the iOS release.

## Before Filling App Store Connect

- Publish `docs/release/privacy-policy.md` at a stable public HTTPS URL.
- Publish `docs/release/support.md` at a stable public HTTPS URL.
- Use the final public URLs below in App Store Connect.

The repo had no configured git remote on March 18, 2026, so the markdown files in `docs/release/` are draft source material, not yet public endpoints.

## Core Fields

- App Name: `AllCheck`
- Subtitle: `Checklist routines you can trust`
- Category: `Productivity`
- Secondary Category: `Utilities`
- Keywords: `checklist,routine,packing,travel,readiness,productivity`
- Copyright: `2026 Guolite`

## URLs

- Support URL: `https://gallantguo.com/allcheck/support/`
- Privacy Policy URL: `https://gallantguo.com/allcheck/privacy/`

## Description

AllCheck is a local-first checklist app for repeatable routines where the outcome matters just as much as the steps.

Use it to prepare for the moments where you want a clear answer before you move on:

- Ready to leave home
- Ready to board a flight
- Ready to send an email
- Ready to hand off a project

Create reusable checklists, run them as many times as you need, and reset them for a clean pass whenever you want. All checklist data stays on the device.

## Promotional Text

Build repeatable routines, run them with confidence, and know when you are actually ready.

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

- App Store Connect encryption answer: `No`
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

## App Review Notes

AllCheck stores checklist data locally on the device and does not require an account.

The app requests Motion access only to support the optional shake-to-reset gesture on supported iPhones. Reviewers do not need to shake the device to test reset behavior:

1. Open any checklist run.
2. Tap the visible reset icon above the verdict bar.
3. Confirm `Start over`.

If needed, reviewers can also open Settings and change Reset behavior to `Long press`.
