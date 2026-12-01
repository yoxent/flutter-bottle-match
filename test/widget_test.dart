import 'package:flutter/material.dart';
import 'package:flutter_bottle_match/app.dart';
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

  testWidgets('settings picks the background theme', (tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final settings = MemorySettingsRepository();
    await _pumpApp(tester, settings: settings);

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('settings-panel')), findsOneWidget);
    expect(find.text('Background theme'), findsOneWidget);
    expect(find.text('Figma'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('background-theme')));
    await tester.tap(find.byKey(const Key('background-theme')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('background-theme-bubble')));
    await tester.pumpAndSettle();

    expect(settings.value.backgroundTheme.name, 'bubble');
    expect(find.text('Bubble'), findsOneWidget);

    await tester.tap(find.byKey(const Key('close-settings')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('settings-panel')), findsNothing);
    expect(find.byKey(const Key('nav-pearl-sweep')), findsNothing);
    expect(find.byKey(const Key('hero-dangling-lights')), findsNothing);

    // Christmas: lights return; hero still has no header art.
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('background-theme')));
    await tester.tap(find.byKey(const Key('background-theme')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('background-theme-christmas')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('close-settings')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('hero-dangling-lights')), findsOneWidget);
    expect(find.byKey(const Key('nav-pearl-sweep')), findsNothing);
    expect(find.byKey(const Key('nav-header-backdrop')), findsNothing);

    // Back to Figma: logo hero; no Christmas dangling lights.
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('background-theme')));
    await tester.tap(find.byKey(const Key('background-theme')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('background-theme-figma')));
    await tester.pumpAndSettle();
    expect(settings.value.backgroundTheme.name, 'figma');
    await tester.tap(find.byKey(const Key('close-settings')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('home-icon')), findsOneWidget);
    expect(find.byKey(const Key('hero-dangling-lights')), findsNothing);
    expect(find.text('Create A Match'), findsOneWidget);
  });

  testWidgets('an in-progress match opens as paused recovery', (tester) async {
    final matches = MemoryMatchRepository()..active = sampleMatch();
    await _pumpApp(tester, matches: matches);

    expect(matches.active!.phase.name, 'paused');
    expect(find.text('Create A Match'), findsOneWidget);

    final context = tester.element(find.byKey(const Key('new-game')));
    GoRouter.of(context).go('/recovery');
    await tester.pumpAndSettle();

    expect(find.textContaining('not reshuffled'), findsOneWidget);
    expect(find.textContaining('Maya, Leo'), findsOneWidget);
  });

  testWidgets('volume buttons step by five percent from 70', (tester) async {
    final settings = MemorySettingsRepository();
    await _pumpApp(tester, settings: settings);

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();

    expect(find.text('70%'), findsNWidgets(3));
    final increase = find.byTooltip('Increase Music volume');
    await tester.ensureVisible(increase);
    await tester.tap(increase);
    await tester.pumpAndSettle();

    expect(settings.value.bgmVolume, 75);
    expect(find.text('75%'), findsOneWidget);
    expect(find.text('70%'), findsNWidgets(2));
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
