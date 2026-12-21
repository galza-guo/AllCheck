import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ko.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ja'),
    Locale('ko'),
    Locale('zh'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'AllCheck'**
  String get appName;

  /// No description provided for @newChecklist.
  ///
  /// In en, this message translates to:
  /// **'New checklist'**
  String get newChecklist;

  /// No description provided for @editChecklist.
  ///
  /// In en, this message translates to:
  /// **'Edit checklist'**
  String get editChecklist;

  /// No description provided for @titleLabel.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get titleLabel;

  /// No description provided for @actionLabel.
  ///
  /// In en, this message translates to:
  /// **'Action'**
  String get actionLabel;

  /// No description provided for @titlePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Send Email'**
  String get titlePlaceholder;

  /// No description provided for @actionPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'send email'**
  String get actionPlaceholder;

  /// No description provided for @itemsHeading.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get itemsHeading;

  /// No description provided for @itemPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Check item'**
  String get itemPlaceholder;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @duplicate.
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get duplicate;

  /// No description provided for @startOver.
  ///
  /// In en, this message translates to:
  /// **'Start over'**
  String get startOver;

  /// No description provided for @startOverChecklistQuestion.
  ///
  /// In en, this message translates to:
  /// **'Start over this checklist?'**
  String get startOverChecklistQuestion;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @ready.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get ready;

  /// No description provided for @notReady.
  ///
  /// In en, this message translates to:
  /// **'Not ready'**
  String get notReady;

  /// No description provided for @deleteChecklistQuestion.
  ///
  /// In en, this message translates to:
  /// **'Delete checklist?'**
  String get deleteChecklistQuestion;

  /// No description provided for @cannotUndo.
  ///
  /// In en, this message translates to:
  /// **'This cannot be undone.'**
  String get cannotUndo;

  /// No description provided for @saveChangesQuestion.
  ///
  /// In en, this message translates to:
  /// **'Save changes?'**
  String get saveChangesQuestion;

  /// No description provided for @unsavedChangesBody.
  ///
  /// In en, this message translates to:
  /// **'You have unsaved changes.'**
  String get unsavedChangesBody;

  /// No description provided for @discard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discard;

  /// No description provided for @createFirstChecklist.
  ///
  /// In en, this message translates to:
  /// **'Create your first checklist'**
  String get createFirstChecklist;

  /// No description provided for @libraryEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Build a repeatable routine, run it, and leave with confidence.'**
  String get libraryEmptyBody;

  /// No description provided for @addAtLeastOneItem.
  ///
  /// In en, this message translates to:
  /// **'Add at least one item.'**
  String get addAtLeastOneItem;

  /// No description provided for @reminderHeading.
  ///
  /// In en, this message translates to:
  /// **'Reminder'**
  String get reminderHeading;

  /// No description provided for @remindersHeading.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get remindersHeading;

  /// No description provided for @remindMe.
  ///
  /// In en, this message translates to:
  /// **'Remind me'**
  String get remindMe;

  /// No description provided for @reminderNumber.
  ///
  /// In en, this message translates to:
  /// **'Reminder {number}'**
  String reminderNumber(int number);

  /// No description provided for @addAnotherReminder.
  ///
  /// In en, this message translates to:
  /// **'Add another reminder'**
  String get addAnotherReminder;

  /// No description provided for @addReminder.
  ///
  /// In en, this message translates to:
  /// **'Add a reminder'**
  String get addReminder;

  /// No description provided for @removeReminder.
  ///
  /// In en, this message translates to:
  /// **'Remove reminder'**
  String get removeReminder;

  /// No description provided for @deleteReminder.
  ///
  /// In en, this message translates to:
  /// **'Delete reminder'**
  String get deleteReminder;

  /// No description provided for @monthlyReminderSummary.
  ///
  /// In en, this message translates to:
  /// **'Monthly on {day}'**
  String monthlyReminderSummary(int day);

  /// No description provided for @yearlyReminderSummary.
  ///
  /// In en, this message translates to:
  /// **'Yearly on {date}'**
  String yearlyReminderSummary(String date);

  /// No description provided for @repeatLabel.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get repeatLabel;

  /// No description provided for @repeatNever.
  ///
  /// In en, this message translates to:
  /// **'One-off'**
  String get repeatNever;

  /// No description provided for @repeatDaily.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get repeatDaily;

  /// No description provided for @repeatWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get repeatWeekly;

  /// No description provided for @repeatMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get repeatMonthly;

  /// No description provided for @repeatYearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get repeatYearly;

  /// No description provided for @chooseDate.
  ///
  /// In en, this message translates to:
  /// **'Choose date'**
  String get chooseDate;

  /// No description provided for @chooseTime.
  ///
  /// In en, this message translates to:
  /// **'Choose time'**
  String get chooseTime;

  /// No description provided for @dayLabel.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get dayLabel;

  /// No description provided for @monthLabel.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get monthLabel;

  /// No description provided for @weekdayMondayShort.
  ///
  /// In en, this message translates to:
  /// **'Mo'**
  String get weekdayMondayShort;

  /// No description provided for @weekdayTuesdayShort.
  ///
  /// In en, this message translates to:
  /// **'Tu'**
  String get weekdayTuesdayShort;

  /// No description provided for @weekdayWednesdayShort.
  ///
  /// In en, this message translates to:
  /// **'We'**
  String get weekdayWednesdayShort;

  /// No description provided for @weekdayThursdayShort.
  ///
  /// In en, this message translates to:
  /// **'Th'**
  String get weekdayThursdayShort;

  /// No description provided for @weekdayFridayShort.
  ///
  /// In en, this message translates to:
  /// **'Fr'**
  String get weekdayFridayShort;

  /// No description provided for @weekdaySaturdayShort.
  ///
  /// In en, this message translates to:
  /// **'Sa'**
  String get weekdaySaturdayShort;

  /// No description provided for @weekdaySundayShort.
  ///
  /// In en, this message translates to:
  /// **'Su'**
  String get weekdaySundayShort;

  /// No description provided for @reminderMustBeFuture.
  ///
  /// In en, this message translates to:
  /// **'One-time reminders need a future date and time.'**
  String get reminderMustBeFuture;

  /// No description provided for @reminderPermissionTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off'**
  String get reminderPermissionTitle;

  /// No description provided for @reminderPermissionBody.
  ///
  /// In en, this message translates to:
  /// **'The reminder was saved, but AllCheck cannot notify you until notifications are allowed in system settings. On Android, exact alarms may also need permission.'**
  String get reminderPermissionBody;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @checklistDuplicated.
  ///
  /// In en, this message translates to:
  /// **'Checklist duplicated'**
  String get checklistDuplicated;

  /// No description provided for @progressLabel.
  ///
  /// In en, this message translates to:
  /// **'{checked} of {total} checked'**
  String progressLabel(int checked, int total);

  /// No description provided for @completionHistory.
  ///
  /// In en, this message translates to:
  /// **'Completion history'**
  String get completionHistory;

  /// No description provided for @completionCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Completed once} other{Completed {count} times}}'**
  String completionCount(int count);

  /// No description provided for @noCompletionsYet.
  ///
  /// In en, this message translates to:
  /// **'No completions yet.'**
  String get noCompletionsYet;

  /// No description provided for @stateUntouched.
  ///
  /// In en, this message translates to:
  /// **'Untouched'**
  String get stateUntouched;

  /// No description provided for @stateInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get stateInProgress;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @settingsPreferences.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get settingsPreferences;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsLanguageDescription.
  ///
  /// In en, this message translates to:
  /// **'Choose the app language or follow the system setting.'**
  String get settingsLanguageDescription;

  /// No description provided for @settingsLanguageSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get settingsLanguageSystem;

  /// No description provided for @settingsLanguageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get settingsLanguageEnglish;

  /// No description provided for @settingsLanguageChinese.
  ///
  /// In en, this message translates to:
  /// **'中文'**
  String get settingsLanguageChinese;

  /// No description provided for @settingsLanguageJapanese.
  ///
  /// In en, this message translates to:
  /// **'日本語'**
  String get settingsLanguageJapanese;

  /// No description provided for @settingsLanguageKorean.
  ///
  /// In en, this message translates to:
  /// **'한국어'**
  String get settingsLanguageKorean;

  /// No description provided for @settingsResetBehavior.
  ///
  /// In en, this message translates to:
  /// **'Reset behavior'**
  String get settingsResetBehavior;

  /// No description provided for @settingsResetBehaviorDescription.
  ///
  /// In en, this message translates to:
  /// **'Automatic uses shake on supported phones and long press elsewhere.'**
  String get settingsResetBehaviorDescription;

  /// No description provided for @settingsResetBehaviorAutomatic.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get settingsResetBehaviorAutomatic;

  /// No description provided for @settingsResetBehaviorShake.
  ///
  /// In en, this message translates to:
  /// **'Shake'**
  String get settingsResetBehaviorShake;

  /// No description provided for @settingsResetBehaviorLongPress.
  ///
  /// In en, this message translates to:
  /// **'Long press'**
  String get settingsResetBehaviorLongPress;

  /// No description provided for @settingsICloud.
  ///
  /// In en, this message translates to:
  /// **'iCloud'**
  String get settingsICloud;

  /// No description provided for @settingsICloudSync.
  ///
  /// In en, this message translates to:
  /// **'Checklist sync'**
  String get settingsICloudSync;

  /// No description provided for @settingsICloudWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get settingsICloudWaiting;

  /// No description provided for @settingsICloudSyncing.
  ///
  /// In en, this message translates to:
  /// **'Syncing…'**
  String get settingsICloudSyncing;

  /// No description provided for @settingsICloudUpToDate.
  ///
  /// In en, this message translates to:
  /// **'Up to date'**
  String get settingsICloudUpToDate;

  /// No description provided for @settingsICloudTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Tap to try again'**
  String get settingsICloudTryAgain;

  /// No description provided for @settingsICloudSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in to iCloud'**
  String get settingsICloudSignIn;

  /// No description provided for @settingsICloudRestricted.
  ///
  /// In en, this message translates to:
  /// **'Restricted'**
  String get settingsICloudRestricted;

  /// No description provided for @settingsICloudTemporarilyUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Temporarily unavailable'**
  String get settingsICloudTemporarilyUnavailable;

  /// No description provided for @settingsICloudUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Not supported'**
  String get settingsICloudUnsupported;

  /// No description provided for @settingsICloudUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get settingsICloudUnavailable;

  /// No description provided for @settingsOnboarding.
  ///
  /// In en, this message translates to:
  /// **'Onboarding'**
  String get settingsOnboarding;

  /// No description provided for @settingsReplayOnboarding.
  ///
  /// In en, this message translates to:
  /// **'Try the guided example'**
  String get settingsReplayOnboarding;

  /// No description provided for @settingsReplayOnboardingDescription.
  ///
  /// In en, this message translates to:
  /// **'Practice on a sample list.'**
  String get settingsReplayOnboardingDescription;

  /// No description provided for @settingsReplayOnboardingQuestion.
  ///
  /// In en, this message translates to:
  /// **'Try the guided example?'**
  String get settingsReplayOnboardingQuestion;

  /// No description provided for @settingsReplayOnboardingBody.
  ///
  /// In en, this message translates to:
  /// **'The example has its own list. Your checks and history stay as they are.'**
  String get settingsReplayOnboardingBody;

  /// No description provided for @settingsReplay.
  ///
  /// In en, this message translates to:
  /// **'Replay'**
  String get settingsReplay;

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAbout;

  /// No description provided for @settingsAboutDescription.
  ///
  /// In en, this message translates to:
  /// **'Local-first checklists for repeatable routines and ready-or-not decisions.'**
  String get settingsAboutDescription;

  /// No description provided for @settingsPrivacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get settingsPrivacyPolicy;

  /// No description provided for @settingsPrivacyPolicyDescription.
  ///
  /// In en, this message translates to:
  /// **'Read how AllCheck handles data and permissions.'**
  String get settingsPrivacyPolicyDescription;

  /// No description provided for @settingsSupport.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get settingsSupport;

  /// No description provided for @settingsSupportDescription.
  ///
  /// In en, this message translates to:
  /// **'Troubleshooting and what to include when you ask for help.'**
  String get settingsSupportDescription;

  /// No description provided for @settingsMoreProjects.
  ///
  /// In en, this message translates to:
  /// **'More by Me'**
  String get settingsMoreProjects;

  /// No description provided for @moreProjectsTitle.
  ///
  /// In en, this message translates to:
  /// **'More by Me'**
  String get moreProjectsTitle;

  /// No description provided for @moreProjectsOpenProject.
  ///
  /// In en, this message translates to:
  /// **'Open project'**
  String get moreProjectsOpenProject;

  /// No description provided for @settingsVersion.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get settingsVersion;

  /// No description provided for @settingsStoredLocally.
  ///
  /// In en, this message translates to:
  /// **'Reusable lists sync through private iCloud. History and reminders stay on this device.'**
  String get settingsStoredLocally;

  /// No description provided for @privacyPolicyStoredLocally.
  ///
  /// In en, this message translates to:
  /// **'Reusable lists sync through private iCloud. History and reminders stay on this device.'**
  String get privacyPolicyStoredLocally;

  /// No description provided for @privacyPolicyNoAccounts.
  ///
  /// In en, this message translates to:
  /// **'AllCheck does not require an account or collect sign-in data.'**
  String get privacyPolicyNoAccounts;

  /// No description provided for @privacyPolicyNoTracking.
  ///
  /// In en, this message translates to:
  /// **'AllCheck does not include ads, analytics, or third-party tracking.'**
  String get privacyPolicyNoTracking;

  /// No description provided for @privacyPolicyMotion.
  ///
  /// In en, this message translates to:
  /// **'Motion access is used only for the optional shake-to-reset gesture on supported iPhones.'**
  String get privacyPolicyMotion;

  /// No description provided for @privacyPolicyNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notification access is used only for checklist reminders you choose to schedule.'**
  String get privacyPolicyNotifications;

  /// No description provided for @privacyPolicyDevices.
  ///
  /// In en, this message translates to:
  /// **'Your paired Apple Watch receives the current checklist, including one-time items. The iPhone app icon menu shows the first four list names.'**
  String get privacyPolicyDevices;

  /// No description provided for @supportVersionContext.
  ///
  /// In en, this message translates to:
  /// **'If something feels wrong, include your app version and what you were doing.'**
  String get supportVersionContext;

  /// No description provided for @supportChecklistContext.
  ///
  /// In en, this message translates to:
  /// **'Describe the checklist you opened and the step that failed.'**
  String get supportChecklistContext;

  /// No description provided for @supportResetContext.
  ///
  /// In en, this message translates to:
  /// **'Mention whether reset was set to Automatic, Shake, or Long press.'**
  String get supportResetContext;

  /// No description provided for @supportFlowContext.
  ///
  /// In en, this message translates to:
  /// **'Say whether the issue happened during onboarding, editing, or a normal run.'**
  String get supportFlowContext;

  /// No description provided for @restartTooltip.
  ///
  /// In en, this message translates to:
  /// **'Start over'**
  String get restartTooltip;

  /// No description provided for @reorderItemTooltip.
  ///
  /// In en, this message translates to:
  /// **'Reorder item'**
  String get reorderItemTooltip;

  /// No description provided for @removeItemTooltip.
  ///
  /// In en, this message translates to:
  /// **'Remove item'**
  String get removeItemTooltip;

  /// No description provided for @onboardingWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome to AllCheck. Tap Leave Home to try your first checklist.'**
  String get onboardingWelcome;

  /// No description provided for @onboardingFirstCheck.
  ///
  /// In en, this message translates to:
  /// **'Start by checking one item.'**
  String get onboardingFirstCheck;

  /// No description provided for @onboardingUncheck.
  ///
  /// In en, this message translates to:
  /// **'Changed your mind? Tap it again to uncheck it.'**
  String get onboardingUncheck;

  /// No description provided for @onboardingFinishList.
  ///
  /// In en, this message translates to:
  /// **'Check all items.'**
  String get onboardingFinishList;

  /// No description provided for @onboardingReadyState.
  ///
  /// In en, this message translates to:
  /// **'You\'re ready to leave home.'**
  String get onboardingReadyState;

  /// No description provided for @onboardingResetInstruction.
  ///
  /// In en, this message translates to:
  /// **'Want to begin again? Shake your phone or tap the Reset button to Start Over.'**
  String get onboardingResetInstruction;

  /// No description provided for @onboardingBackToLibrary.
  ///
  /// In en, this message translates to:
  /// **'Back to your checklists.'**
  String get onboardingBackToLibrary;

  /// No description provided for @onboardingCreatePrompt.
  ///
  /// In en, this message translates to:
  /// **'Now make your own.'**
  String get onboardingCreatePrompt;

  /// No description provided for @onboardingFinalFinish.
  ///
  /// In en, this message translates to:
  /// **'You\'re all set!'**
  String get onboardingFinalFinish;

  /// No description provided for @onboardingFinalPrompt.
  ///
  /// In en, this message translates to:
  /// **'When you\'re ready, create one of your own.'**
  String get onboardingFinalPrompt;

  /// No description provided for @onboardingReadyContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get onboardingReadyContinue;

  /// No description provided for @onboardingAccessibleWelcomeAction.
  ///
  /// In en, this message translates to:
  /// **'Open Leave Home'**
  String get onboardingAccessibleWelcomeAction;

  /// No description provided for @onboardingAccessibleFirstCheckAction.
  ///
  /// In en, this message translates to:
  /// **'Check the first item'**
  String get onboardingAccessibleFirstCheckAction;

  /// No description provided for @onboardingAccessibleUncheckAction.
  ///
  /// In en, this message translates to:
  /// **'Uncheck the first item'**
  String get onboardingAccessibleUncheckAction;

  /// No description provided for @onboardingAccessibleFinishListAction.
  ///
  /// In en, this message translates to:
  /// **'Check all items'**
  String get onboardingAccessibleFinishListAction;

  /// No description provided for @onboardingAccessibleResetAction.
  ///
  /// In en, this message translates to:
  /// **'Start Over'**
  String get onboardingAccessibleResetAction;

  /// No description provided for @onboardingAccessibleCreateAction.
  ///
  /// In en, this message translates to:
  /// **'Create your own checklist'**
  String get onboardingAccessibleCreateAction;

  /// No description provided for @readyTo.
  ///
  /// In en, this message translates to:
  /// **'Ready to {action}'**
  String readyTo(Object action);

  /// No description provided for @notReadyTo.
  ///
  /// In en, this message translates to:
  /// **'Not ready to {action}'**
  String notReadyTo(Object action);

  /// No description provided for @requiredField.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get requiredField;

  /// No description provided for @duplicateChecklistTitle.
  ///
  /// In en, this message translates to:
  /// **'{title} Copy'**
  String duplicateChecklistTitle(String title);

  /// No description provided for @reminderChannelName.
  ///
  /// In en, this message translates to:
  /// **'Checklist reminders'**
  String get reminderChannelName;

  /// No description provided for @reminderChannelDescription.
  ///
  /// In en, this message translates to:
  /// **'Reminders to open and complete a specific checklist.'**
  String get reminderChannelDescription;

  /// No description provided for @starterLeaveHomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave Home'**
  String get starterLeaveHomeTitle;

  /// No description provided for @starterLeaveHomeAction.
  ///
  /// In en, this message translates to:
  /// **'leave home'**
  String get starterLeaveHomeAction;

  /// No description provided for @starterLeaveHomeKeys.
  ///
  /// In en, this message translates to:
  /// **'Keys'**
  String get starterLeaveHomeKeys;

  /// No description provided for @starterLeaveHomeWallet.
  ///
  /// In en, this message translates to:
  /// **'Wallet'**
  String get starterLeaveHomeWallet;

  /// No description provided for @starterLeaveHomePhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get starterLeaveHomePhone;

  /// No description provided for @starterLeaveHomeHeadphones.
  ///
  /// In en, this message translates to:
  /// **'Headphones'**
  String get starterLeaveHomeHeadphones;

  /// No description provided for @starterSendEmailTitle.
  ///
  /// In en, this message translates to:
  /// **'Send Email'**
  String get starterSendEmailTitle;

  /// No description provided for @starterSendEmailAction.
  ///
  /// In en, this message translates to:
  /// **'send email'**
  String get starterSendEmailAction;

  /// No description provided for @starterSendEmailSenderMailbox.
  ///
  /// In en, this message translates to:
  /// **'Sender mailbox'**
  String get starterSendEmailSenderMailbox;

  /// No description provided for @starterSendEmailRecipient.
  ///
  /// In en, this message translates to:
  /// **'Recipient'**
  String get starterSendEmailRecipient;

  /// No description provided for @starterSendEmailCcAndBcc.
  ///
  /// In en, this message translates to:
  /// **'CC and BCC'**
  String get starterSendEmailCcAndBcc;

  /// No description provided for @starterSendEmailSubjectLine.
  ///
  /// In en, this message translates to:
  /// **'Subject line'**
  String get starterSendEmailSubjectLine;

  /// No description provided for @starterSendEmailAttachment.
  ///
  /// In en, this message translates to:
  /// **'Attachment'**
  String get starterSendEmailAttachment;

  /// No description provided for @starterSendDocumentTitle.
  ///
  /// In en, this message translates to:
  /// **'Send Document'**
  String get starterSendDocumentTitle;

  /// No description provided for @starterSendDocumentAction.
  ///
  /// In en, this message translates to:
  /// **'send document'**
  String get starterSendDocumentAction;

  /// No description provided for @starterSendDocumentCorrectFileName.
  ///
  /// In en, this message translates to:
  /// **'Correct file name'**
  String get starterSendDocumentCorrectFileName;

  /// No description provided for @starterSendDocumentHeaderAndPageNumber.
  ///
  /// In en, this message translates to:
  /// **'Header and page number'**
  String get starterSendDocumentHeaderAndPageNumber;

  /// No description provided for @starterSendDocumentCommentsRemoved.
  ///
  /// In en, this message translates to:
  /// **'Comments removed'**
  String get starterSendDocumentCommentsRemoved;

  /// No description provided for @starterSendDocumentFootnotesReviewed.
  ///
  /// In en, this message translates to:
  /// **'Footnotes reviewed'**
  String get starterSendDocumentFootnotesReviewed;

  /// No description provided for @starterSendDocumentFontChecked.
  ///
  /// In en, this message translates to:
  /// **'Font checked'**
  String get starterSendDocumentFontChecked;

  /// No description provided for @addItem.
  ///
  /// In en, this message translates to:
  /// **'Add item'**
  String get addItem;

  /// No description provided for @thisTimeOnly.
  ///
  /// In en, this message translates to:
  /// **'This time only'**
  String get thisTimeOnly;

  /// No description provided for @thisTime.
  ///
  /// In en, this message translates to:
  /// **'This time'**
  String get thisTime;

  /// No description provided for @everyTime.
  ///
  /// In en, this message translates to:
  /// **'Every time'**
  String get everyTime;

  /// No description provided for @viewRecord.
  ///
  /// In en, this message translates to:
  /// **'View record'**
  String get viewRecord;

  /// No description provided for @addFuture.
  ///
  /// In en, this message translates to:
  /// **'Add to future checks'**
  String get addFuture;

  /// No description provided for @futureHint.
  ///
  /// In en, this message translates to:
  /// **'Applies from the next check. This record stays the same.'**
  String get futureHint;

  /// No description provided for @futureEdit.
  ///
  /// In en, this message translates to:
  /// **'Item changes apply from the next check.'**
  String get futureEdit;

  /// No description provided for @futureSaved.
  ///
  /// In en, this message translates to:
  /// **'Added to future checks'**
  String get futureSaved;

  /// No description provided for @alreadyOnList.
  ///
  /// In en, this message translates to:
  /// **'Already on this list'**
  String get alreadyOnList;

  /// No description provided for @checkAgain.
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get checkAgain;

  /// No description provided for @startCheck.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get startCheck;

  /// No description provided for @resumeCheck.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get resumeCheck;

  /// No description provided for @leftToCheck.
  ///
  /// In en, this message translates to:
  /// **'{count} left'**
  String leftToCheck(int count);

  /// No description provided for @lastChecked.
  ///
  /// In en, this message translates to:
  /// **'Checked {when}'**
  String lastChecked(String when);

  /// No description provided for @startedCheck.
  ///
  /// In en, this message translates to:
  /// **'Started {when}'**
  String startedCheck(String when);

  /// No description provided for @dateOnly.
  ///
  /// In en, this message translates to:
  /// **'Time only'**
  String get dateOnly;

  /// No description provided for @restarted.
  ///
  /// In en, this message translates to:
  /// **'Started over'**
  String get restarted;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @closeDemo.
  ///
  /// In en, this message translates to:
  /// **'End tour'**
  String get closeDemo;

  /// No description provided for @actionOptional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get actionOptional;

  /// No description provided for @listChanged.
  ///
  /// In en, this message translates to:
  /// **'This checklist changed. Please reopen it.'**
  String get listChanged;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ja', 'ko', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ja':
      return AppLocalizationsJa();
    case 'ko':
      return AppLocalizationsKo();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
