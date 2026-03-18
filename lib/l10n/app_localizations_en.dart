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
  String get share => 'Share';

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
  String get checklistDuplicated => 'Checklist duplicated';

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
  String get settingsOnboarding => 'Onboarding';

  @override
  String get settingsReplayOnboarding => 'Replay onboarding';

  @override
  String get settingsReplayOnboardingDescription =>
      'Walk through the starter checklist again.';

  @override
  String get settingsReplayOnboardingQuestion => 'Replay onboarding?';

  @override
  String get settingsReplayOnboardingBody =>
      'This will restart the tutorial. Your checklists stay intact.';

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
  String get settingsVersion => 'Version';

  @override
  String get settingsStoredLocally =>
      'Everything is stored locally on this device.';

  @override
  String get privacyPolicyStoredLocally =>
      'All checklist data is stored only on this device.';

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
  String get privacyPolicySharing =>
      'Sharing happens only when you choose Share and uses the system share sheet.';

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
  String get onboardingFinishList => 'Check the rest of the list.';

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
  String get onboardingAccessibleFinishListAction =>
      'Check the rest of the list';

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
}
