// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'AllCheck';

  @override
  String get newChecklist => 'New checklist';

  @override
  String get editChecklist => 'Edit checklist';

  @override
  String get titleLabel => 'Title';

  @override
  String get actionLabel => 'Action';

  @override
  String get titlePlaceholder => 'Send Email';

  @override
  String get actionPlaceholder => 'send email';

  @override
  String get itemsHeading => 'Items';

  @override
  String get itemPlaceholder => 'Check item';

  @override
  String get add => 'Add';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get cancel => 'Cancel';

  @override
  String get duplicate => 'Duplicate';

  @override
  String get startOver => 'Start over';

  @override
  String get startOverChecklistQuestion => 'Start over this checklist?';

  @override
  String get edit => 'Edit';

  @override
  String get ready => 'Ready';

  @override
  String get notReady => 'Not ready';

  @override
  String get deleteChecklistQuestion => 'Delete checklist?';

  @override
  String get cannotUndo => 'This cannot be undone.';

  @override
  String get saveChangesQuestion => 'Save changes?';

  @override
  String get unsavedChangesBody => 'You have unsaved changes.';

  @override
  String get discard => 'Discard';

  @override
  String get createFirstChecklist => 'Create your first checklist';

  @override
  String get libraryEmptyBody =>
      'Build a repeatable routine, run it, and leave with confidence.';

  @override
  String get addAtLeastOneItem => 'Add at least one item.';

  @override
  String get reminderHeading => 'Reminder';

  @override
  String get remindersHeading => 'Reminders';

  @override
  String get remindMe => 'Remind me';

  @override
  String reminderNumber(int number) {
    return 'Reminder $number';
  }

  @override
  String get addAnotherReminder => 'Add another reminder';

  @override
  String get addReminder => 'Add a reminder';

  @override
  String get removeReminder => 'Remove reminder';

  @override
  String get deleteReminder => 'Delete reminder';

  @override
  String monthlyReminderSummary(int day) {
    return 'Monthly on $day';
  }

  @override
  String yearlyReminderSummary(String date) {
    return 'Yearly on $date';
  }

  @override
  String get repeatLabel => 'Repeat';

  @override
  String get repeatNever => 'One-off';

  @override
  String get repeatDaily => 'Every day';

  @override
  String get repeatWeekly => 'Weekly';

  @override
  String get repeatMonthly => 'Monthly';

  @override
  String get repeatYearly => 'Yearly';

  @override
  String get chooseDate => 'Choose date';

  @override
  String get chooseTime => 'Choose time';

  @override
  String get dayLabel => 'Day';

  @override
  String get monthLabel => 'Month';

  @override
  String get weekdayMondayShort => 'Mo';

  @override
  String get weekdayTuesdayShort => 'Tu';

  @override
  String get weekdayWednesdayShort => 'We';

  @override
  String get weekdayThursdayShort => 'Th';

  @override
  String get weekdayFridayShort => 'Fr';

  @override
  String get weekdaySaturdayShort => 'Sa';

  @override
  String get weekdaySundayShort => 'Su';

  @override
  String get reminderMustBeFuture =>
      'One-time reminders need a future date and time.';

  @override
  String get reminderPermissionTitle => 'Notifications are off';

  @override
  String get reminderPermissionBody =>
      'The reminder was saved, but AllCheck cannot notify you until notifications are allowed in system settings. On Android, exact alarms may also need permission.';

  @override
  String get ok => 'OK';

  @override
  String get checklistDuplicated => 'Checklist duplicated';

  @override
  String progressLabel(int checked, int total) {
    return '$checked of $total checked';
  }

  @override
  String get completionHistory => 'Completion history';

  @override
  String completionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Completed $count times',
      one: 'Completed once',
    );
    return '$_temp0';
  }

  @override
  String get noCompletionsYet => 'No completions yet.';

  @override
  String get stateUntouched => 'Untouched';

  @override
  String get stateInProgress => 'In progress';

  @override
  String get settings => 'Settings';

  @override
  String get settingsPreferences => 'Preferences';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsLanguageDescription =>
      'Choose the app language or follow the system setting.';

  @override
  String get settingsLanguageSystem => 'System';

  @override
  String get settingsLanguageEnglish => 'English';

  @override
  String get settingsLanguageChinese => '中文';

  @override
  String get settingsLanguageJapanese => '日本語';

  @override
  String get settingsLanguageKorean => '한국어';

  @override
  String get settingsResetBehavior => 'Reset behavior';

  @override
  String get settingsResetBehaviorDescription =>
      'Automatic uses shake on supported phones and long press elsewhere.';

  @override
  String get settingsResetBehaviorAutomatic => 'Automatic';

  @override
  String get settingsResetBehaviorShake => 'Shake';

  @override
  String get settingsResetBehaviorLongPress => 'Long press';

  @override
  String get settingsICloud => 'iCloud';

  @override
  String get settingsICloudSync => 'Checklist sync';

  @override
  String get settingsICloudWaiting => 'Waiting';

  @override
  String get settingsICloudSyncing => 'Syncing…';

  @override
  String get settingsICloudUpToDate => 'Up to date';

  @override
  String get settingsICloudTryAgain => 'Tap to try again';

  @override
  String get settingsICloudSignIn => 'Sign in to iCloud';

  @override
  String get settingsICloudRestricted => 'Restricted';

  @override
  String get settingsICloudTemporarilyUnavailable => 'Temporarily unavailable';

  @override
  String get settingsICloudUnsupported => 'Not supported';

  @override
  String get settingsICloudUnavailable => 'Unavailable';

  @override
  String get settingsOnboarding => 'Onboarding';

  @override
  String get settingsReplayOnboarding => 'Try the guided example';

  @override
  String get settingsReplayOnboardingDescription =>
      'Practice on a sample list.';

  @override
  String get settingsReplayOnboardingQuestion => 'Try the guided example?';

  @override
  String get settingsReplayOnboardingBody =>
      'The example has its own list. Your checks and history stay as they are.';

  @override
  String get settingsReplay => 'Replay';

  @override
  String get settingsAbout => 'About';

  @override
  String get settingsAboutDescription =>
      'Local-first checklists for repeatable routines and ready-or-not decisions.';

  @override
  String get settingsPrivacyPolicy => 'Privacy Policy';

  @override
  String get settingsPrivacyPolicyDescription =>
      'Read how AllCheck handles data and permissions.';

  @override
  String get settingsSupport => 'Support';

  @override
  String get settingsSupportDescription =>
      'Troubleshooting and what to include when you ask for help.';

  @override
  String get settingsMoreProjects => 'More by Me';

  @override
  String get moreProjectsTitle => 'More by Me';

  @override
  String get moreProjectsOpenProject => 'Open project';

  @override
  String get settingsVersion => 'Version';

  @override
  String get settingsStoredLocally =>
      'Reusable lists sync through private iCloud. History and reminders stay on this device.';

  @override
  String get privacyPolicyStoredLocally =>
      'Reusable lists sync through private iCloud. History and reminders stay on this device.';

  @override
  String get privacyPolicyNoAccounts =>
      'AllCheck does not require an account or collect sign-in data.';

  @override
  String get privacyPolicyNoTracking =>
      'AllCheck does not include ads, analytics, or third-party tracking.';

  @override
  String get privacyPolicyMotion =>
      'Motion access is used only for the optional shake-to-reset gesture on supported iPhones.';

  @override
  String get privacyPolicyNotifications =>
      'Notification access is used only for checklist reminders you choose to schedule.';

  @override
  String get privacyPolicyDevices =>
      'Your paired Apple Watch receives the current checklist, including one-time items. The iPhone app icon menu shows the first four list names.';

  @override
  String get supportVersionContext =>
      'If something feels wrong, include your app version and what you were doing.';

  @override
  String get supportChecklistContext =>
      'Describe the checklist you opened and the step that failed.';

  @override
  String get supportResetContext =>
      'Mention whether reset was set to Automatic, Shake, or Long press.';

  @override
  String get supportFlowContext =>
      'Say whether the issue happened during onboarding, editing, or a normal run.';

  @override
  String get restartTooltip => 'Start over';

  @override
  String get reorderItemTooltip => 'Reorder item';

  @override
  String get removeItemTooltip => 'Remove item';

  @override
  String get onboardingWelcome =>
      'Welcome to AllCheck. Tap Leave Home to try your first checklist.';

  @override
  String get onboardingFirstCheck => 'Start by checking one item.';

  @override
  String get onboardingUncheck =>
      'Changed your mind? Tap it again to uncheck it.';

  @override
  String get onboardingFinishList => 'Check all items.';

  @override
  String get onboardingReadyState => 'You\'re ready to leave home.';

  @override
  String get onboardingResetInstruction =>
      'Want to begin again? Shake your phone or tap the Reset button to Start Over.';

  @override
  String get onboardingBackToLibrary => 'Back to your checklists.';

  @override
  String get onboardingCreatePrompt => 'Now make your own.';

  @override
  String get onboardingFinalFinish => 'You\'re all set!';

  @override
  String get onboardingFinalPrompt =>
      'When you\'re ready, create one of your own.';

  @override
  String get onboardingReadyContinue => 'Continue';

  @override
  String get onboardingAccessibleWelcomeAction => 'Open Leave Home';

  @override
  String get onboardingAccessibleFirstCheckAction => 'Check the first item';

  @override
  String get onboardingAccessibleUncheckAction => 'Uncheck the first item';

  @override
  String get onboardingAccessibleFinishListAction => 'Check all items';

  @override
  String get onboardingAccessibleResetAction => 'Start Over';

  @override
  String get onboardingAccessibleCreateAction => 'Create your own checklist';

  @override
  String readyTo(Object action) {
    return 'Ready to $action';
  }

  @override
  String notReadyTo(Object action) {
    return 'Not ready to $action';
  }

  @override
  String get requiredField => 'Required';

  @override
  String duplicateChecklistTitle(String title) {
    return '$title Copy';
  }

  @override
  String get reminderChannelName => 'Checklist reminders';

  @override
  String get reminderChannelDescription =>
      'Reminders to open and complete a specific checklist.';

  @override
  String get starterLeaveHomeTitle => 'Leave Home';

  @override
  String get starterLeaveHomeAction => 'leave home';

  @override
  String get starterLeaveHomeKeys => 'Keys';

  @override
  String get starterLeaveHomeWallet => 'Wallet';

  @override
  String get starterLeaveHomePhone => 'Phone';

  @override
  String get starterLeaveHomeHeadphones => 'Headphones';

  @override
  String get starterSendEmailTitle => 'Send Email';

  @override
  String get starterSendEmailAction => 'send email';

  @override
  String get starterSendEmailSenderMailbox => 'Sender mailbox';

  @override
  String get starterSendEmailRecipient => 'Recipient';

  @override
  String get starterSendEmailCcAndBcc => 'CC and BCC';

  @override
  String get starterSendEmailSubjectLine => 'Subject line';

  @override
  String get starterSendEmailAttachment => 'Attachment';

  @override
  String get starterSendDocumentTitle => 'Send Document';

  @override
  String get starterSendDocumentAction => 'send document';

  @override
  String get starterSendDocumentCorrectFileName => 'Correct file name';

  @override
  String get starterSendDocumentHeaderAndPageNumber => 'Header and page number';

  @override
  String get starterSendDocumentCommentsRemoved => 'Comments removed';

  @override
  String get starterSendDocumentFootnotesReviewed => 'Footnotes reviewed';

  @override
  String get starterSendDocumentFontChecked => 'Font checked';

  @override
  String get addItem => 'Add item';

  @override
  String get thisTimeOnly => 'This time only';

  @override
  String get thisTime => 'This time';

  @override
  String get everyTime => 'Every time';

  @override
  String get viewRecord => 'View record';

  @override
  String get addFuture => 'Add to future checks';

  @override
  String get futureHint =>
      'Applies from the next check. This record stays the same.';

  @override
  String get futureEdit => 'Item changes apply from the next check.';

  @override
  String get futureSaved => 'Added to future checks';

  @override
  String get alreadyOnList => 'Already on this list';

  @override
  String get checkAgain => 'Check again';

  @override
  String get startCheck => 'Start';

  @override
  String get resumeCheck => 'Resume';

  @override
  String leftToCheck(int count) {
    return '$count left';
  }

  @override
  String lastChecked(String when) {
    return 'Checked $when';
  }

  @override
  String startedCheck(String when) {
    return 'Started $when';
  }

  @override
  String get dateOnly => 'Time only';

  @override
  String get restarted => 'Started over';

  @override
  String get undo => 'Undo';

  @override
  String get closeDemo => 'End tour';

  @override
  String get actionOptional => 'Optional';

  @override
  String get listChanged => 'This checklist changed. Please reopen it.';
}
