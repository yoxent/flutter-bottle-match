import 'package:flutter_bottle_match/application/controllers/settings_controller.dart';
import 'package:flutter_bottle_match/application/providers.dart';
import 'package:flutter_bottle_match/domain/models/app_settings.dart';
import 'package:flutter_bottle_match/domain/repositories/settings_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'a later volume change is visible before a slow save finishes',
    () async {
      final repository = _SlowSettingsRepository()
        ..delay = const Duration(milliseconds: 200);
      final container = ProviderContainer(
        overrides: [settingsRepositoryProvider.overrideWithValue(repository)],
      );
      addTearDown(container.dispose);
      await container.read(settingsControllerProvider.future);

      final first = container
          .read(settingsControllerProvider.notifier)
          .setMasterVolume(50);
      final second = container
          .read(settingsControllerProvider.notifier)
          .setMasterVolume(40);
      await Future<void>.delayed(Duration.zero);

      expect(
        container.read(settingsControllerProvider).requireValue.masterVolume,
        40,
      );

      await Future.wait([first, second]);
      expect(repository.value.masterVolume, 40);
    },
  );
}

class _SlowSettingsRepository implements SettingsRepository {
  AppSettings value = const AppSettings();
  Duration delay = Duration.zero;

  @override
  Future<AppSettings> read() async => value;

  @override
  Future<void> save(AppSettings settings) async {
    if (delay > Duration.zero) {
      await Future<void>.delayed(delay);
    }
    value = settings;
  }
}
