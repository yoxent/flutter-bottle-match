import 'package:flutter/material.dart';
import 'package:flutter_bottle_match/app.dart';
import 'package:flutter_bottle_match/domain/models/background_theme.dart';
import 'package:flutter_bottle_match/core/constants/app_info.dart';
import 'package:flutter_bottle_match/application/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'support/match_fixtures.dart';
import 'support/memory_repositories.dart';
import 'support/silent_sound_output.dart';

void main() {
  testWidgets('home shows the icon and create match control', (tester) async {
    await _pumpApp(tester);

    expect(find.byKey(const Key('home-icon')), findsOneWidget);
    expect(find.byKey(const Key('nav-header-backdrop')), findsNothing);
    expect(find.byKey(const Key('nav-pearl-sweep')), findsNothing);
    expect(find.byKey(const Key('hero-dangling-lights')), findsNothing);
    expect(find.text('Create A Match'), findsOneWidget);
    expect(find.byTooltip('Settings'), findsOneWidget);
    expect(find.text('Bottle Match'), findsNothing);
    expect(find.text(AppInfo.version), findsNothing);
    expect(find.text('New game'), findsNothing);
    expect(find.text('Physical Companion'), findsNothing);
    expect(find.text('Fully Digital'), findsNothing);
    expect(find.byKey(const Key('continue-saved-match')), findsNothing);

    await tester.tap(find.byKey(const Key('new-game')));
    await tester.pumpAndSettle();

    expect(find.text('Gather your crew'), findsOneWidget);
  });

  testWidgets('settings changes reduced motion', (tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final settings = MemorySettingsRepository();
    await _pumpApp(tester, settings: settings);

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('settings-panel')), findsOneWidget);
    await tester.ensureVisible(find.text('Reduced motion'));
    await tester.tap(find.text('Reduced motion'));
    await tester.pumpAndSettle();

    expect(settings.value.reducedMotion, isTrue);
  });

  testWidgets('settings hides theme selector; christmas is default chrome', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final settings = MemorySettingsRepository();
    await _pumpApp(tester, settings: settings);

    expect(settings.value.backgroundTheme, BackgroundTheme.christmas);

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('settings-panel')), findsOneWidget);
    expect(find.text('Background theme'), findsNothing);
    expect(find.byKey(const Key('background-theme')), findsNothing);
    await tester.tap(find.byKey(const Key('close-settings')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('home-icon')), findsOneWidget);
    expect(find.byKey(const Key('hero-dangling-lights')), findsNothing);
    expect(find.text('Create A Match'), findsOneWidget);

    await settings.save(
      settings.value.copyWith(backgroundTheme: BackgroundTheme.bubble),
    );
    await _pumpApp(tester, settings: settings);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('hero-dangling-lights')), findsNothing);
    expect(find.byKey(const Key('nav-pearl-sweep')), findsNothing);
  });

  testWidgets('an in-progress match is paused on launch', (tester) async {
    final matches = MemoryMatchRepository()..active = sampleMatch();
    await _pumpApp(tester, matches: matches);

    expect(matches.active!.phase.name, 'paused');
    expect(find.text('Create A Match'), findsOneWidget);

    // Recovery screen is flag-off; /recovery redirects home.
    final context = tester.element(find.byKey(const Key('new-game')));
    GoRouter.of(context).go('/recovery');
    await tester.pumpAndSettle();

    expect(find.text('Create A Match'), findsOneWidget);
    expect(find.textContaining('not reshuffled'), findsNothing);
  });

  testWidgets('settings shows master, music, and effects sliders', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final settings = MemorySettingsRepository();
    await _pumpApp(tester, settings: settings);

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();

    expect(find.text('Master volume'), findsOneWidget);
    expect(find.text('Background music'), findsOneWidget);
    expect(find.text('Sound effects'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Image &&
            widget.image is AssetImage &&
            (widget.image as AssetImage).assetName ==
                'assets/images/UI/screen/panels/panel-recap.png',
      ),
      findsOneWidget,
    );
    expect(find.text('70%'), findsNWidgets(3));
    expect(find.byType(Switch), findsNothing);

    await tester.ensureVisible(find.byTooltip('Increase Master volume'));
    await tester.tap(find.byTooltip('Increase Master volume'));
    await tester.pumpAndSettle();
    expect(settings.value.masterVolume, 75);

    await tester.ensureVisible(find.byTooltip('Decrease Background music'));
    await tester.tap(find.byTooltip('Decrease Background music'));
    await tester.pumpAndSettle();
    expect(settings.value.bgmVolume, 65);
  });
}

Future<void> _pumpApp(
  WidgetTester tester, {
  MemoryMatchRepository? matches,
  MemorySettingsRepository? settings,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        matchRepositoryProvider.overrideWithValue(
          matches ?? MemoryMatchRepository(),
        ),
        settingsRepositoryProvider.overrideWithValue(
          settings ?? MemorySettingsRepository(),
        ),
        soundOutputProvider.overrideWithValue(const SilentSoundOutput()),
      ],
      child: const ColorfulBottleMatchApp(),
    ),
  );
  await tester.pumpAndSettle();
}
