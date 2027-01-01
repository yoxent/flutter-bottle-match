import 'package:flutter/material.dart';
import 'package:flutter_bottle_match/app.dart';
import 'package:flutter_bottle_match/application/providers.dart';
import 'package:flutter_bottle_match/domain/models/app_settings.dart';
import 'package:flutter_bottle_match/domain/repositories/settings_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/memory_repositories.dart';
import '../support/silent_sound_output.dart';

void main() {
  testWidgets('dragging a volume slider snaps to 5% without waiting on save', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final settings = _SlowSettingsRepository()
      ..delay = const Duration(milliseconds: 300);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          matchRepositoryProvider.overrideWithValue(MemoryMatchRepository()),
          settingsRepositoryProvider.overrideWithValue(settings),
          soundOutputProvider.overrideWithValue(const SilentSoundOutput()),
        ],
        child: const ColorfulBottleMatchApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();

    final slider = find.byKey(const Key('master-volume-slider'));
    await tester.ensureVisible(slider);
    await tester.pumpAndSettle();

    final rect = tester.getRect(slider);
    final gesture = await tester.startGesture(rect.center);
    await tester.pump();
    await gesture.moveBy(Offset(rect.width * 0.22, 0));
    await tester.pump();

    final masterSlider = tester.widget<Slider>(slider);
    expect(masterSlider.value % 5, 0);
    expect(masterSlider.value, isNot(70));
    expect(find.text('${masterSlider.value.round()}%'), findsWidgets);
    expect(settings.value.masterVolume, 70);

    await gesture.up();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pump(const Duration(milliseconds: 350));
    expect(settings.value.masterVolume, masterSlider.value.round());
    expect(settings.value.masterVolume % 5, 0);
  });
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
