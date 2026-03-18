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
