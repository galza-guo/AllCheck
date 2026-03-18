import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../models/app_settings.dart';
import '../models/onboarding_progress.dart';

class AppPreferencesRepository {
  AppPreferencesRepository._({this.basePath, this.inMemoryPreferences});

  final String? basePath;
  AppPreferences? inMemoryPreferences;

  static Future<AppPreferencesRepository> create() async {
    final directory = await getApplicationDocumentsDirectory();
    return AppPreferencesRepository._(basePath: directory.path);
  }

  factory AppPreferencesRepository.forTesting(String path) {
    return AppPreferencesRepository._(basePath: path);
  }

  factory AppPreferencesRepository.inMemory([Object? initialValue]) {
    final preferences = switch (initialValue) {
      AppPreferences preferences => preferences,
      OnboardingProgress onboardingProgress => AppPreferences(
        onboardingProgress: onboardingProgress,
      ),
      null => const AppPreferences(),
      _ => throw ArgumentError.value(
        initialValue,
        'initialValue',
        'Expected AppPreferences, OnboardingProgress, or null.',
      ),
    };
    return AppPreferencesRepository._(inMemoryPreferences: preferences);
  }

  Future<AppPreferences> loadPreferences() async {
    if (inMemoryPreferences != null) {
      return inMemoryPreferences!;
    }

    final file = await _storageFile();
    if (!await file.exists()) {
      return const AppPreferences();
    }

    try {
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is! Map<String, dynamic>) {
        return const AppPreferences();
      }

      return AppPreferences.fromJson(decoded);
    } catch (_) {
      return const AppPreferences();
    }
  }

  Future<void> savePreferences(AppPreferences preferences) async {
    if (inMemoryPreferences != null) {
      inMemoryPreferences = preferences;
      return;
    }

    final file = await _storageFile();
    await file.writeAsString(jsonEncode(preferences.toJson()));
  }

  Future<OnboardingProgress> loadOnboardingProgress() async {
    return (await loadPreferences()).onboardingProgress;
  }

  Future<void> saveOnboardingProgress(OnboardingProgress progress) async {
    final preferences = await loadPreferences();
    await savePreferences(
      preferences.copyWith(onboardingProgress: progress),
    );
  }

  Future<File> _storageFile() async {
    final targetPath = basePath;
    if (targetPath == null) {
      throw StateError('A repository base path is required for disk storage.');
    }

    return File('$targetPath/app_preferences.json');
  }
}
