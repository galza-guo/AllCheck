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

AllCheck turns the routines you repeat into reusable checklists with one clear answer: ready or not ready.

Use it for the moments where a missed step matters:

- Ready to leave home
- Ready to board a flight
- Ready to send an email
- Ready to hand off a project

Create a checklist once, run it whenever you need it, and see exactly what is left before you go. When every item is complete, AllCheck gives you a clear ready verdict.

AllCheck now includes an Apple Watch companion. View your checklists, check or uncheck items with haptic feedback, follow progress with glanceable rings, and reset a run from your wrist. Checklist creation and editing remain on iPhone, while current progress stays in sync with the paired Apple Watch.

AllCheck is now also available for Mac. If you use the companion app on both your iPhone and Mac, checklist definitions can privately sync through iCloud. You can also use AllCheck entirely on one device. Current checklist runs, completion history, and reminders remain on the device where you use them.

Set a reminder, pick up where you left off, or start a fresh check. Add a one-time item like a gift for a friend, or keep it for every check. Review what you checked and when. Older records show the completion date and time.

Use AllCheck in English, Simplified Chinese, Japanese, or Korean.

No in-app account. No ads. No analytics. No third-party tracking.

## Promotional Text

Now on Apple Watch: check routines from your wrist, feel every completed step, and celebrate when you are ready.

## What’s New in 1.2

```text
AllCheck 1.2 brings your checklists to Apple Watch:

• Check and uncheck items from your wrist with haptic feedback.
• Follow progress with rings, then finish with an animated “You’re ready” celebration.
• Reset a run from the Watch library or from inside a checklist.
• Changes stay in sync with the paired iPhone. Create and edit checklists on iPhone.
```

### Simplified Chinese

```text
AllCheck 1.2 现已支持 Apple Watch：

• 在手腕上勾选或取消勾选项目，并获得触感反馈。
• 通过进度圆环掌握状态，完成清单时欣赏“准备妥当”庆祝动画。
• 可从手表清单列表或清单内部快速重置。
• 更改会与配对的 iPhone 同步。清单的创建和编辑仍在 iPhone 上完成。
```

### Japanese

```text
AllCheck 1.2 が Apple Watch に対応しました：

• 手首から項目をチェック／解除し、触覚フィードバックで確認できます。
• リングで進捗を確認し、完了時には「準備完了」のアニメーションを楽しめます。
• Watch の一覧画面またはチェックリスト内からリセットできます。
• 変更はペアリングした iPhone と同期されます。作成と編集は iPhone で行います。
```

### Korean

```text
AllCheck 1.2에서 Apple Watch를 지원합니다:

• 손목에서 항목을 선택하거나 해제하고 햅틱 피드백을 받을 수 있습니다.
• 진행 링으로 상태를 확인하고 완료하면 “준비 완료” 애니메이션을 볼 수 있습니다.
• Watch 목록이나 체크리스트 화면에서 진행 상태를 재설정할 수 있습니다.
• 변경 사항은 페어링된 iPhone과 동기화됩니다. 체크리스트 생성과 편집은 iPhone에서 진행합니다.
```

## App Privacy Answers

Based on the current app behavior:

- Data collection: `No data collected by the developer or third-party partners`
- Tracking: `No`
- Accounts or sign-in: `No`
- Analytics: `No`
- Advertising: `No`
- Motion access: used only on-device for the optional shake-to-reset gesture
- Your paired Watch receives the current list, including one-time items.
- iCloud: checklist definitions may sync through the user’s private CloudKit database; the developer cannot access a user’s private database

Reconfirm these answers if app behavior changes before submission.

## Export Compliance

- If App Store Connect asks, choose the path for encryption limited to Apple’s operating system.
- Extra export-compliance documentation: `Not required`
- Xcode declaration: `ITSAppUsesNonExemptEncryption = NO`

Reconfirm this if the app adds custom encryption or VPN/security features before submission.

## Screenshots

Provide both iPhone and Apple Watch screenshots for this release. Apple requires Apple Watch screenshots when a watchOS app is included. Use one consistent Watch size across every localization; `396 x 484` matches Apple Watch Series 7 and is suitable for the current test device.

Capture at least these flows:

1. Library screen with starter checklists
2. Adding a one-time item to Leave Home
3. Run screen in a ready state
4. Edit screen while creating a checklist
5. Settings screen with Privacy Policy and Support rows

Capture at least these Apple Watch flows:

1. Library screen with progress rings
2. Checklist screen with checked and unchecked items
3. Full-screen ready celebration

If App Store Connect requests only one iPhone screenshot set, upload the highest required iPhone size and let Apple scale down to smaller iPhone displays.

### Suggested Screenshot Captions

Use these as your overlay text or screenshot planning lines if you want:

1. `Repeat routines. One clear answer.`
2. `See what is done and what is left.`
3. `Finish with a ready-or-not verdict.`
4. `Build your own reusable checklist.`
5. `Adjust reset, language, and support.`

## App Review Notes

AllCheck is a local-first checklist app for iPhone with an Apple Watch companion. It does not require an in-app account or sign-in. A separate macOS companion app is available; private iCloud checklist-definition sync is optional, and reviewers can use the iPhone app fully without iCloud.

Suggested review path:

1. Open any checklist from the library.
2. Check items and confirm the verdict changes from `Not ready` to `Ready`.
3. Tap **View record** and check the saved steps and time.
4. Tap **Check again**. Confirm the new run starts with empty checkboxes.

Suggested Apple Watch review path:

1. Install the included watchOS app on a Watch paired with the review iPhone.
2. Open AllCheck on iPhone once, then open AllCheck on Apple Watch.
3. Open a checklist and check items. Each check provides haptic feedback.
4. Check the final item and confirm that the localized ready message and completion animation appear.
5. Return to the Watch library, swipe left on a checklist, and use Reset. Reset is also available inside the checklist.

The Apple Watch companion views and updates current checklist runs. Creating and editing checklist definitions remains on iPhone.

The app requests Motion access only to support the optional shake-to-reset gesture on supported iPhones. It requests notification access only when a user chooses to schedule a checklist reminder. Reviewers do not need to shake the device to test reset behavior. They can ignore or deny the motion permission and use the reset icon during an unfinished check.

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
