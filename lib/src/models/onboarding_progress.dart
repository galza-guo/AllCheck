enum OnboardingStep {
  welcome,
  checkFirstItem,
  uncheckFirstItem,
  finishChecklist,
  readyState,
  resetChecklist,
  backToLibrary,
  complete,
}

class OnboardingProgress {
  const OnboardingProgress({
    required this.hasSeenOnboarding,
    required this.step,
    required this.hasShownLibraryPrompt,
  });

  static const firstLaunch = OnboardingProgress(
    hasSeenOnboarding: false,
    step: OnboardingStep.welcome,
    hasShownLibraryPrompt: false,
  );

  final bool hasSeenOnboarding;
  final OnboardingStep step;
  final bool hasShownLibraryPrompt;

  Map<String, dynamic> toJson() => {
    'hasSeenOnboarding': hasSeenOnboarding,
    'step': step.name,
    'hasShownLibraryPrompt': hasShownLibraryPrompt,
  };

  factory OnboardingProgress.fromJson(Map<String, dynamic> json) {
    final step = _stepFromName(json['step']);
    final hasSeenOnboarding = _boolFromValue(json['hasSeenOnboarding']);
    final hasShownLibraryPrompt = _boolFromValue(json['hasShownLibraryPrompt']);

    if (step == null ||
        hasSeenOnboarding == null ||
        hasShownLibraryPrompt == null) {
      return firstLaunch;
    }

    return OnboardingProgress(
      hasSeenOnboarding: hasSeenOnboarding,
      step: step,
      hasShownLibraryPrompt: hasShownLibraryPrompt,
    );
  }

  static bool? _boolFromValue(Object? value) {
    if (value is bool) {
      return value;
    }

    return null;
  }

  static OnboardingStep? _stepFromName(Object? value) {
    if (value is! String) {
      return null;
    }

    for (final step in OnboardingStep.values) {
      if (step.name == value) {
        return step;
      }
    }

    return null;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }

    return other is OnboardingProgress &&
        other.hasSeenOnboarding == hasSeenOnboarding &&
        other.step == step &&
        other.hasShownLibraryPrompt == hasShownLibraryPrompt;
  }

  @override
  int get hashCode =>
      Object.hash(hasSeenOnboarding, step, hasShownLibraryPrompt);
}
