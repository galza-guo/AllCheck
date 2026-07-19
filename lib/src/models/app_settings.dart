import 'package:flutter/widgets.dart';

import 'onboarding_progress.dart';

enum AppLocaleMode { system, english, chinese, japanese, korean }

enum HiddenResetMode { auto, shake, longPress }

class AppPreferences {
  const AppPreferences({
    this.onboardingProgress = OnboardingProgress.firstLaunch,
    this.localeMode = AppLocaleMode.system,
    this.hiddenResetMode = HiddenResetMode.auto,
  });

  final OnboardingProgress onboardingProgress;
  final AppLocaleMode localeMode;
  final HiddenResetMode hiddenResetMode;

  Locale? get locale {
    return switch (localeMode) {
      AppLocaleMode.system => null,
      AppLocaleMode.english => const Locale('en'),
      AppLocaleMode.chinese => const Locale('zh'),
      AppLocaleMode.japanese => const Locale('ja'),
      AppLocaleMode.korean => const Locale('ko'),
    };
  }

  AppPreferences copyWith({
    OnboardingProgress? onboardingProgress,
    AppLocaleMode? localeMode,
    HiddenResetMode? hiddenResetMode,
  }) {
    return AppPreferences(
      onboardingProgress: onboardingProgress ?? this.onboardingProgress,
      localeMode: localeMode ?? this.localeMode,
      hiddenResetMode: hiddenResetMode ?? this.hiddenResetMode,
    );
  }

  Map<String, dynamic> toJson() => {
    ...onboardingProgress.toJson(),
    'localeMode': localeMode.name,
    'hiddenResetMode': hiddenResetMode.name,
  };

  factory AppPreferences.fromJson(Map<String, dynamic> json) {
    return AppPreferences(
      onboardingProgress: OnboardingProgress.fromJson(json),
      localeMode:
          _localeModeFromName(json['localeMode']) ?? AppLocaleMode.system,
      hiddenResetMode:
          _hiddenResetModeFromName(json['hiddenResetMode']) ??
          HiddenResetMode.auto,
    );
  }

  static AppLocaleMode? _localeModeFromName(Object? value) {
    if (value is! String) {
      return null;
    }

    for (final mode in AppLocaleMode.values) {
      if (mode.name == value) {
        return mode;
      }
    }

    return null;
  }

  static HiddenResetMode? _hiddenResetModeFromName(Object? value) {
    if (value is! String) {
      return null;
    }

    for (final mode in HiddenResetMode.values) {
      if (mode.name == value) {
        return mode;
      }
    }

    return null;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }

    return other is AppPreferences &&
        other.onboardingProgress == onboardingProgress &&
        other.localeMode == localeMode &&
        other.hiddenResetMode == hiddenResetMode;
  }

  @override
  int get hashCode =>
      Object.hash(onboardingProgress, localeMode, hiddenResetMode);
}
