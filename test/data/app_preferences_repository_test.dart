import 'dart:io';

import 'package:checklist/src/data/app_preferences_repository.dart';
import 'package:checklist/src/models/onboarding_progress.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'returns first-launch onboarding progress when storage is empty',
    () async {
      final tempDir = await Directory.systemTemp.createTemp('app_prefs_test_');
      addTearDown(() => tempDir.delete(recursive: true));

      final repository = AppPreferencesRepository.forTesting(tempDir.path);

      final loaded = await repository.loadOnboardingProgress();

      expect(loaded, OnboardingProgress.firstLaunch);
    },
  );

  test('saves and reloads onboarding progress from disk', () async {
    final tempDir = await Directory.systemTemp.createTemp('app_prefs_test_');
    addTearDown(() => tempDir.delete(recursive: true));

    final repository = AppPreferencesRepository.forTesting(tempDir.path);
    const progress = OnboardingProgress(
      hasSeenOnboarding: false,
      step: OnboardingStep.uncheckFirstItem,
      hasShownLibraryPrompt: false,
    );

    await repository.saveOnboardingProgress(progress);
    final loaded = await repository.loadOnboardingProgress();

    expect(loaded, progress);
  });

  test(
    'falls back to first-launch onboarding progress for malformed persisted json',
    () async {
      final tempDir = await Directory.systemTemp.createTemp('app_prefs_test_');
      addTearDown(() => tempDir.delete(recursive: true));

      final file = File('${tempDir.path}/app_preferences.json');
      await file.writeAsString('{"hasSeenOnboarding":');

      final repository = AppPreferencesRepository.forTesting(tempDir.path);

      await expectLater(
        repository.loadOnboardingProgress(),
        completion(OnboardingProgress.firstLaunch),
      );
    },
  );

  test(
    'falls back to first-launch onboarding progress for non-map persisted json',
    () async {
      final tempDir = await Directory.systemTemp.createTemp('app_prefs_test_');
      addTearDown(() => tempDir.delete(recursive: true));

      final file = File('${tempDir.path}/app_preferences.json');
      await file.writeAsString('["unexpected"]');

      final repository = AppPreferencesRepository.forTesting(tempDir.path);

      await expectLater(
        repository.loadOnboardingProgress(),
        completion(OnboardingProgress.firstLaunch),
      );
    },
  );

  test(
    'falls back to first-launch onboarding progress for an unknown persisted step',
    () async {
      final tempDir = await Directory.systemTemp.createTemp('app_prefs_test_');
      addTearDown(() => tempDir.delete(recursive: true));

      final file = File('${tempDir.path}/app_preferences.json');
      await file.writeAsString('''
{"hasSeenOnboarding":true,"step":"retiredStep","hasShownLibraryPrompt":true}
''');

      final repository = AppPreferencesRepository.forTesting(tempDir.path);

      expect(repository.loadOnboardingProgress, returnsNormally);
      expect(
        await repository.loadOnboardingProgress(),
        OnboardingProgress.firstLaunch,
      );
    },
  );

  test(
    'falls back to first-launch onboarding progress for wrong-typed boolean flags',
    () async {
      final tempDir = await Directory.systemTemp.createTemp('app_prefs_test_');
      addTearDown(() => tempDir.delete(recursive: true));

      final file = File('${tempDir.path}/app_preferences.json');
      await file.writeAsString('''
{"hasSeenOnboarding":"yes","step":"checkFirstItem","hasShownLibraryPrompt":1}
''');

      final repository = AppPreferencesRepository.forTesting(tempDir.path);

      await expectLater(
        repository.loadOnboardingProgress(),
        completion(OnboardingProgress.firstLaunch),
      );
    },
  );

  test(
    'stores onboarding progress in memory when using the in-memory factory',
    () async {
      final repository = AppPreferencesRepository.inMemory();
      const progress = OnboardingProgress(
        hasSeenOnboarding: true,
        step: OnboardingStep.complete,
        hasShownLibraryPrompt: true,
      );

      await repository.saveOnboardingProgress(progress);
      final loaded = await repository.loadOnboardingProgress();

      expect(loaded, progress);
    },
  );
}
