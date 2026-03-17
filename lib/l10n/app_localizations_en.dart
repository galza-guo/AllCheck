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
  String readyTo(Object action) {
    return 'Ready to $action';
  }

  @override
  String notReadyTo(Object action) {
    return 'Not ready to $action';
  }
}
