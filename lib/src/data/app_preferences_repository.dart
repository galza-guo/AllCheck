import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../models/onboarding_progress.dart';

class AppPreferencesRepository {
  AppPreferencesRepository._({this.basePath, this.inMemoryProgress});

  final String? basePath;
  OnboardingProgress? inMemoryProgress;

  static Future<AppPreferencesRepository> create() async {
    final directory = await getApplicationDocumentsDirectory();
    return AppPreferencesRepository._(basePath: directory.path);
  }

  factory AppPreferencesRepository.forTesting(String path) {
    return AppPreferencesRepository._(basePath: path);
  }

  factory AppPreferencesRepository.inMemory([
    OnboardingProgress initialProgress = OnboardingProgress.firstLaunch,
  ]) {
    return AppPreferencesRepository._(inMemoryProgress: initialProgress);
  }

  Future<OnboardingProgress> loadOnboardingProgress() async {
    if (inMemoryProgress != null) {
      return inMemoryProgress!;
    }

    final file = await _storageFile();
    if (!await file.exists()) {
      return OnboardingProgress.firstLaunch;
    }

    try {
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is! Map<String, dynamic>) {
        return OnboardingProgress.firstLaunch;
      }

      return OnboardingProgress.fromJson(decoded);
    } catch (_) {
      return OnboardingProgress.firstLaunch;
    }
  }

  Future<void> saveOnboardingProgress(OnboardingProgress progress) async {
    if (inMemoryProgress != null) {
      inMemoryProgress = progress;
      return;
    }

    final file = await _storageFile();
    await file.writeAsString(jsonEncode(progress.toJson()));
  }

  Future<File> _storageFile() async {
    final targetPath = basePath;
    if (targetPath == null) {
      throw StateError('A repository base path is required for disk storage.');
    }

    return File('$targetPath/app_preferences.json');
  }
}
