import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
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

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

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

  /// No description provided for @checklistDuplicated.
  ///
  /// In en, this message translates to:
  /// **'Checklist duplicated'**
  String get checklistDuplicated;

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

  /// No description provided for @settingsOnboarding.
  ///
  /// In en, this message translates to:
  /// **'Onboarding'**
  String get settingsOnboarding;

  /// No description provided for @settingsReplayOnboarding.
  ///
  /// In en, this message translates to:
  /// **'Replay onboarding'**
  String get settingsReplayOnboarding;

  /// No description provided for @settingsReplayOnboardingDescription.
  ///
  /// In en, this message translates to:
  /// **'Walk through the starter checklist again.'**
  String get settingsReplayOnboardingDescription;

  /// No description provided for @settingsReplayOnboardingQuestion.
  ///
  /// In en, this message translates to:
  /// **'Replay onboarding?'**
  String get settingsReplayOnboardingQuestion;

  /// No description provided for @settingsReplayOnboardingBody.
  ///
  /// In en, this message translates to:
  /// **'This will restart the tutorial. Your checklists stay intact.'**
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

  /// No description provided for @settingsVersion.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get settingsVersion;

  /// No description provided for @settingsStoredLocally.
  ///
  /// In en, this message translates to:
  /// **'Everything is stored locally on this device.'**
  String get settingsStoredLocally;

  /// No description provided for @privacyPolicyStoredLocally.
  ///
  /// In en, this message translates to:
  /// **'All checklist data is stored only on this device.'**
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

  /// No description provided for @privacyPolicySharing.
  ///
  /// In en, this message translates to:
  /// **'Sharing happens only when you choose Share and uses the system share sheet.'**
  String get privacyPolicySharing;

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
  /// **'Check the rest of the list.'**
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
  /// **'Check the rest of the list'**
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
      <String>['en', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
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
