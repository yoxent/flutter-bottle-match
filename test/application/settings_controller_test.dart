import 'package:flutter_bottle_match/application/controllers/settings_controller.dart';
import 'package:flutter_bottle_match/application/providers.dart';
import 'package:flutter_bottle_match/domain/models/app_settings.dart';
import 'package:flutter_bottle_match/domain/models/background_theme.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/memory_repositories.dart';

void main() {
  test(
    'settings changes are saved and a failed write is rolled back',
    () async {
      final repository = MemorySettingsRepository();
      final container = ProviderContainer(
        overrides: [settingsRepositoryProvider.overrideWithValue(repository)],
      );
      addTearDown(container.dispose);

      final initial = await container.read(settingsControllerProvider.future);
      expect(initial.soundEnabled, isTrue);
      expect(initial.backgroundTheme, BackgroundTheme.christmas);

      await container
          .read(settingsControllerProvider.notifier)
          .setSoundEnabled(false);
      expect(repository.value.soundEnabled, isFalse);

      await container
          .read(settingsControllerProvider.notifier)
          .setMasterVolume(73);
      expect(repository.value.masterVolume, 75);
      expect(AppSettings.snapVolume(72), 70);

      await container
          .read(settingsControllerProvider.notifier)
          .cycleBackgroundTheme();
      expect(repository.value.backgroundTheme, BackgroundTheme.bubble);

      repository.failNextSave = true;
      await expectLater(
        container
            .read(settingsControllerProvider.notifier)
            .setReducedMotion(true),
        throwsStateError,
      );
      expect(
        container.read(settingsControllerProvider).requireValue.reducedMotion,
        isFalse,
      );
      expect(repository.value.reducedMotion, isFalse);
      expect(repository.value.masterVolume, 75);
      expect(repository.value.backgroundTheme, BackgroundTheme.bubble);
    },
  );

  test('a saved sound-off switch becomes master volume 0', () async {
    final repository = MemorySettingsRepository()
      ..value = const AppSettings(soundEnabled: false, masterVolume: 80);
    final container = ProviderContainer(
      overrides: [settingsRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);

    final loaded = await container.read(settingsControllerProvider.future);
    expect(loaded.soundEnabled, isTrue);
    expect(loaded.masterVolume, 0);
    expect(repository.value.soundEnabled, isTrue);
    expect(repository.value.masterVolume, 0);
  });
}
