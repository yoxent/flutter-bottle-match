import 'package:flutter/material.dart';
import 'package:flutter_bottle_match/app.dart';
import 'package:flutter_bottle_match/application/controllers/settings_controller.dart';
import 'package:flutter_bottle_match/application/providers.dart';
import 'package:flutter_bottle_match/domain/models/background_theme.dart';
import 'package:flutter_bottle_match/features/gameplay/physical/player_faces.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/memory_repositories.dart';
import 'support/silent_sound_output.dart';

void main() {
  testWidgets('gather crew steps the count and edits a player', (tester) async {
    await _pump(tester);

    await tester.tap(find.byKey(const Key('new-game')));
    await tester.pumpAndSettle();

    expect(find.text('Gather your crew'), findsOneWidget);
    expect(find.text('2'), findsWidgets);
    expect(find.byKey(const Key('crew-player-0')), findsOneWidget);
    expect(find.byKey(const Key('crew-player-1')), findsOneWidget);
    expect(find.byKey(const Key('crew-player-2')), findsNothing);

    await tester.tap(find.byKey(const Key('more-players')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('crew-player-2')), findsOneWidget);

    await tester.tap(find.byKey(const Key('crew-player-0')));
    await tester.pumpAndSettle();
    expect(find.text('PLAYER 1'), findsOneWidget);
    expect(find.byKey(const Key('edit-mascot-grid')), findsOneWidget);

    await tester.enterText(find.byKey(const Key('edit-player-name')), 'Amy');
    await tester.tap(find.byKey(const Key('edit-mascot-3')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('save-player')));
    await tester.pumpAndSettle();

    expect(find.text('Amy'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('crew-player-0')),
        matching: find.byKey(Key('player-face-${playerFaces[3].label}')),
      ),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('continue-crew')));
    await tester.pumpAndSettle();
    expect(find.text('Match Setup'), findsOneWidget);
    expect(find.byKey(const Key('continue-match-setup')), findsOneWidget);
  });

  testWidgets('gather shows figma chrome on christmas only', (tester) async {
    final settings = MemorySettingsRepository();
    await _pump(tester, settings: settings);

    await tester.tap(find.byKey(const Key('new-game')));
    await tester.pumpAndSettle();

    expect(find.text('Gather your crew'), findsOneWidget);
    expect(find.byKey(const Key('figma-nav-header')), findsOneWidget);
    expect(find.byKey(const Key('figma-pearl-sweep')), findsOneWidget);
    expect(find.byKey(const Key('nav-header-backdrop')), findsNothing);

    final container = ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    );
    await container
        .read(settingsControllerProvider.notifier)
        .setBackgroundTheme(BackgroundTheme.bubble);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('figma-nav-header')), findsNothing);
    expect(find.byKey(const Key('figma-pearl-sweep')), findsNothing);
    expect(find.byKey(const Key('nav-header-backdrop')), findsOneWidget);
  });
}

Future<void> _pump(
  WidgetTester tester, {
  MemorySettingsRepository? settings,
}) async {
  tester.view.physicalSize = const Size(500, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        matchRepositoryProvider.overrideWithValue(MemoryMatchRepository()),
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
