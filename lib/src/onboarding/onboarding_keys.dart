import 'package:flutter/widgets.dart';

class OnboardingKeys {
  const OnboardingKeys._();

  static final libraryLeaveHomeRow = GlobalKey(
    debugLabel: 'onboarding-library-leave-home-row',
  );
  static final libraryCreateButton = GlobalKey(
    debugLabel: 'onboarding-library-create-button',
  );
  static final runFirstItemRow = GlobalKey(
    debugLabel: 'onboarding-run-first-item-row',
  );
  static final runChecklistArea = GlobalKey(
    debugLabel: 'onboarding-run-checklist-area',
  );
  static final runVerdictBar = GlobalKey(
    debugLabel: 'onboarding-run-verdict-bar',
  );
  static final runResetButton = GlobalKey(
    debugLabel: 'onboarding-run-reset-button',
  );
  static final editTitleRow = GlobalKey(
    debugLabel: 'onboarding-edit-title-row',
  );
}
